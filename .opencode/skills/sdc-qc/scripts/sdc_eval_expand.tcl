#!/usr/bin/env tclsh
## ============================================================================
## sdc_eval_expand.tcl  --  "evaluating" SDC flattener
##
## What it does
##   Runs a real (multi-file, proc-heavy) SDC script inside plain tclsh, with
##   the back-end EDA commands replaced by stubs, and writes out ONE flat file
##   in which every SDC command already carries its final evaluated values.
##   No 'set' left, no ${var} left, source-able directly in dc_shell/pt_shell/
##   fc_shell, and every line keeps its origin as a trailing comment.
##
## Why not just 'source' it in the tool
##   Because a tool reports "cannot resolve reference" at runtime but never
##   tells you WHICH variable produced the nonsense period/margin. Evaluating
##   first turns silent wrong numbers into visible ones.
##
## Usage
##   tclsh sdc_eval_expand.tcl -entry <entry.tcl> [-out <flat.sdc>]
##                              [-profile <profile.tcl>] [-var NAME=VALUE]...
##                              [-design <name>] [-strict]
##
##   -entry    entry script of the constraint set (the one the flow sources)
##   -out      output flat file (default: <entry stem>.evaluated.sdc)
##   -profile  profile script sourced BEFORE the entry: set the flow inputs
##             (OPT_STAGE, corner, hierarchy vars, ...) and define the procs
##             that live in files this workspace does not contain.
##             See scripts/sdc_profile.example.tcl
##   -var      one-off override, same as a profile line
##   -design   DESIGN_NAME if the entry expects it from the flow
##   -strict   exit 1 if any command could not be fully resolved
##
## Output markers (machine readable, used by sdc_qc.py verify)
##   #@@ SOURCE  <path>              entering a sourced file
##   #@@ MISSING-SOURCE <path>       source target absent -> those commands absent
##   #@@ ERROR   <file>:<line> :: msg command failed, needs a profile entry
##   #@@ ASSUME  <item> = <value> :: reason
##   #@@ STUB    <cmd> used <n>x    back-end command replaced by a stub
## ============================================================================

set ::sdce_self [file dirname [file normalize [info script]]]

## ---------------------------------------------------------------- helpers ---
proc sdce_die {msg} {
    puts stderr "sdc_eval_expand: $msg"
    puts stderr "usage: tclsh sdc_eval_expand.tcl -entry <entry.tcl> \[-out f.sdc\] \[-profile p.tcl\] \[-var N=V\]... \[-design D\] \[-strict\]"
    exit 2
}

proc sdce_opt_str {name default} {
    if {[info exists ::sdce_opt($name)]} { return $::sdce_opt($name) }
    return $default
}

## ------------------------------------------------------------- arg parse ---
array set ::sdce_opt {}
set ::sdce_vars {}
set ::sdce_strict 0
set i 0
while {$i < [llength $argv]} {
    set a [lindex $argv $i]
    switch -- $a {
        -entry   { incr i; set ::sdce_opt(entry)   [lindex $argv $i] }
        -out     { incr i; set ::sdce_opt(out)     [lindex $argv $i] }
        -profile { incr i; set ::sdce_opt(profile) [lindex $argv $i] }
        -design  { incr i; set ::sdce_opt(design)  [lindex $argv $i] }
        -var     { incr i; lappend ::sdce_vars [lindex $argv $i] }
        -strict  { set ::sdce_strict 1 }
        -h -help --help { sdce_die "help requested" }
        default  {
            if {[string index $a 0] ne "-" && ![info exists ::sdce_opt(entry)]} {
                set ::sdce_opt(entry) $a
            } else {
                sdce_die "unknown option: $a"
            }
        }
    }
    incr i
}
if {![info exists ::sdce_opt(entry)]} { sdce_die "no -entry given" }

set entry [file normalize $::sdce_opt(entry)]
if {![file isfile $entry]} { sdce_die "entry file not found: $entry" }

if {[info exists ::sdce_opt(out)]} {
    set out_name $::sdce_opt(out)
} else {
    set stem [file rootname [file tail $entry]]
    set out_name [file join [file dirname $entry] "${stem}.evaluated.sdc"]
}

## ------------------------------------------------------- assumption store ---
set ::sdce_assum {}
set ::sdce_err   {}
set ::sdce_miss  {}
set ::sdce_stubuse [dict create]

proc __assume {what value reason} {
    lappend ::sdce_assum [list $what $value $reason]
}

## ------------------------------------------------ environment + stub layer ---
## A minimal environment must exist before the entry runs: if these are not
## given, the entry takes a wrong and/or impossible branch. Each one is
## tracked in ::sdce_watch so the footer always reports its FINAL value
## (default, profile-supplied, or -var) together with where it came from.
set ::sdce_watch [dict create]
proc __watch {name reason} { dict set ::sdce_watch $name $reason }
proc __assume {what value reason} {
    lappend ::sdce_assum [list $what $value $reason]
}

foreach spec {{OPT_STAGE dc} {TIMING_CHK IO} {sdc_mode func} {RTL_DFT 0}
              {DESIGN_NAME ""} {corner ""} {synopsys_program_name dc_shell}} {
    lassign $spec v d
    if {![info exists ::$v]} {
        set ::$v $d
        __watch $v "driver default (flow input; the entry never sets it). Override: -var $v=... or a profile line"
    }
}
if {[info exists ::sdce_opt(design)]} {
    set ::DESIGN_NAME $::sdce_opt(design)
    __watch DESIGN_NAME "given on command line (-design)"
}


set ::sdce_clocks {}
source [file join $::sdce_self sdc_tool_stub.tcl]

## ------------------------------------------- output + silencing of script IO ---
set out_fd [open $out_name w]

rename ::puts ::sdce_orig_puts
proc puts {args} { return "" }
proc echo {args} { return "" }
proc p {args}   { return "" }

proc __out {args} { 
    global out_fd
    ::sdce_orig_puts $out_fd {*}$args 
}

## ---------------------------------------------- source interception machinery ---
set ::sdce_src_stack {}
set ::sdce_cur_src "(entry)"
set ::sdce_cur_lin 0
set ::sdce_depth 0
set ::sdce_labels [dict create]
set ::sdce_relroot [file dirname $entry]

proc __escape_busidx {txt} {
    ## In a real tool 'DS[1]' is a bus index; in tclsh it is command
    ## substitution. Escape digit-only brackets so it survives eval as text.
    set LB [format %c 91]
    set RB [format %c 93]
    set BS [format %c 92]
    set out ""
    set n [string length $txt]
    set i 0
    while {$i < $n} {
        set c [string index $txt $i]
        if {[string equal $c $LB]} {
            set nx [string index $txt [expr {$i + 1}]]
            if {[string is digit $nx]} {
                append out $BS $LB
                incr i
                continue
            }
        }
        append out $c
        incr i
    }
    return $out
}

proc __split_commands {txt} {
    ## Return {{startline body} ...} for each COMPLETE logical command.
    ## info complete handles braces, quotes, brackets, backslash continuation.
    set lines [split $txt "\n"]
    set out {}
    set buf ""
    set start 1
    set n [llength $lines]
    for {set i 0} {$i < $n} {incr i} {
        set ln [expr {$i + 1}]
        if {$buf eq ""} { set start $ln }
        append buf [lindex $lines $i] "\n"
        if {![info complete $buf]} { continue }
        set t [string trim $buf]
        if {$t eq "" || [string index $t 0] eq "#"} { set buf ""; continue }
        lappend out [list $start $buf]
        set buf ""
    }
    if {[string trim $buf] ne ""} {
        lappend out [list $start $buf]
    }
    return $out
}

proc __define_blind_stub {cmd} {
    if {[llength [info commands ::$cmd]] > 0} { return 0 }
    proc ::$cmd args [list sdce_track $cmd]
    return 1
}

proc __run_command {body} {
    ## Returns 1 when fully resolved, 0 when something had to be guessed.
    set guard 0
    while {1} {
        if {![catch {uplevel #0 $body} err]} { return 1 }
        incr guard
        if {$guard > 20} {
            __out "#@@ ERROR $::sdce_cur_src:$::sdce_cur_lin :: runaway retry: $err"
            lappend ::sdce_err [list $::sdce_cur_src $::sdce_cur_lin $err]
            return 0
        }
        ## (a) variable never set anywhere -> placeholder + retry
        if {[regexp {^can't read "([^"\{\}]+)".*} $err -> var]} {
            if {[info exists ::sdce_autovar($var)]} {
                __out "#@@ ERROR $::sdce_cur_src:$::sdce_cur_lin :: $err"
                lappend ::sdce_err [list $::sdce_cur_src $::sdce_cur_lin $err]
                return 0
            }
            set ::sdce_autovar($var) 1
            set ::$var "__UNSET_${var}__"
            __assume $var "__UNSET_${var}__" "auto-detected: no 'set $var' in any sourced file (flow/config must supply it); placeholder is intentionally greppable"
            continue
        }
        ## (b) command unknown (proc that lives in a file we do not have)
        if {[regexp {^invalid command name "([^"]+)"} $err -> cmd]} {
            if {[__define_blind_stub $cmd]} {
                __assume $cmd "(auto stub)" "auto-detected: proc '$cmd' is never defined in the sourced files (its defining file is missing); stub returns empty"
                continue
            }
            __out "#@@ ERROR $::sdce_cur_src:$::sdce_cur_lin :: $err"
            lappend ::sdce_err [list $::sdce_cur_src $::sdce_cur_lin $err]
            return 0
        }
        ## (c) anything else: value/arithmetic problem, report and move on
        __out "#@@ ERROR $::sdce_cur_src:$::sdce_cur_lin :: $err"
        lappend ::sdce_err [list $::sdce_cur_src $::sdce_cur_lin $err]
        return 0
    }
}

rename ::source ::sdce_orig_source
proc source {args} {
    set target [lindex $args end]

    ## quiet mode: profile construction (flow inputs, proc patches, LUT files).
    ## execute for side effects only - no SOURCE banner, no capture.
    if {[info exists ::sdce_quiet_source] && $::sdce_quiet_source} {
        set saved_src $::sdce_cur_src
        set saved_lin $::sdce_cur_lin
        set ::sdce_cur_src $target
        set fd [open $target r]
        set txt [read $fd]
        close $fd
        set base [file dirname $target]
        regsub -all {\[file dirname \[file normalize \[info script\]\]\]} $txt $base txt
        regsub -all {\[file normalize \[info script\]\]} $txt $target txt
        set txt [__escape_busidx $txt]
        foreach rec [__split_commands $txt] {
            set ::sdce_cur_lin [lindex $rec 0]
            catch {uplevel #0 [lindex $rec 1]}
        }
        set ::sdce_cur_src $saved_src
        set ::sdce_cur_lin $saved_lin
        return ""
    }

    ## [info script] inside the sourced text refers to the file being sourced;
    ## at eval time it would refer to this driver, so substitute the caller's
    ## directory textually (the scripts use it only to build sibling paths).
    if {![file isfile $target]} {
        __out "#@@ MISSING-SOURCE $target"
        lappend ::sdce_miss [list $target $::sdce_cur_src $::sdce_cur_lin]
        return ""
    }
    set depth [incr ::sdce_depth]
    set saved_src $::sdce_cur_src
    set saved_lin $::sdce_cur_lin
    set ::sdce_cur_src $target

    __out "#@@ SOURCE $target"
    set fd [open $target r]
    set txt [read $fd]
    close $fd

    set base [file dirname $target]
    regsub -all {\[file dirname \[file normalize \[info script\]\]\]} $txt $base txt
    regsub -all {\[file normalize \[info script\]\]} $txt $target txt
    set txt [__escape_busidx $txt]

    foreach rec [__split_commands $txt] {
        set ::sdce_cur_lin [lindex $rec 0]
        __run_command [lindex $rec 1]
    }

    set ::sdce_cur_src $saved_src
    set ::sdce_cur_lin $saved_lin
    incr ::sdce_depth -1
    return ""
}

## --------------------------------------------------- SDC command capture layer ---
## Every command in this list is intercepted: its arity has already been
## resolved by tclsh, so what we print are final values, not expressions.
set ::sdce_captured {
    create_clock create_generated_clock remove_clock
    set_clock_groups set_multicycle_path set_false_path set_max_delay set_min_delay
    set_input_delay set_output_delay set_input_transition set_load
    set_clock_uncertainty remove_clock_uncertainty set_clock_transition
    set_clock_latency set_clock_gating_check set_data_check
    set_case_analysis set_disable_timing set_disable_clock_gating_check
    set_max_transition set_max_capacitance set_max_fanout
    set_sense set_propagated_clock set_ideal_network set_timing_derate
    group_path set_units set_operating_conditions set_wire_load_mode
    set_driving_cell set_bus_skew
}

proc __flatten_args {args} {
    ## keep option/value grouping; a value that came back empty leaves a
    ## visible double space, which the verifier flags.
    return [join $args " "]
}

proc __capture {cmd args} {
    if {$cmd eq "create_clock" || $cmd eq "create_generated_clock"} {
        __sdce_register_clock {*}$args
    }
    set text [__flatten_args {*}$args]
    __out "$cmd $text ;# [__short_src]:$::sdce_cur_lin"
    return ""
}

proc __short_src {} {
    ## provenance should stay readable: path relative to the entry's directory
    set p $::sdce_cur_src
    if {[dict exists $::sdce_labels $p]} { return [dict get $::sdce_labels $p] }
    set lab $p
    set root $::sdce_relroot
    if {$root ne "" && [string first "$root/" $p] == 0} {
        set lab [string range $p [expr {[string length $root] + 1}] end]
    } else {
        set lab [file tail $p]
    }
    dict set ::sdce_labels $p $lab
    return $lab
}

foreach c $::sdce_captured {
    if {[llength [info commands ::$c]] > 0} { rename ::$c ::sdce_orig_$c }
    interp alias {} ::$c {} __capture $c
}

## ---- profile: load AFTER the intercepting source is installed ---------------
## A profile may itself source tool-flavoured files (e.g. the LUT proc file
## whose internal source uses -e/-v). Quiet mode keeps profile internals out
## of the flattened output; the intercepting source handles -e/-v via
## 'lindex $args end'.
if {[info exists ::sdce_opt(profile)]} {
    if {![file isfile $::sdce_opt(profile)]} { sdce_die "profile not found: $::sdce_opt(profile)" }
    set ::sdce_quiet_source 1
    source $::sdce_opt(profile)
    unset ::sdce_quiet_source
    __assume profile [file tail $::sdce_opt(profile)] "project profile sourced before the entry; values it sets are the caller's, not guessed"
} else {
    __assume profile "(none)" "no profile given: missing procs/files are stubbed blindly -> check #@@ ERROR lines"
}

## -var overrides applied AFTER the profile so they always win
foreach kv $::sdce_vars {
    set eq [string first "=" $kv]
    if {$eq < 1} { sdce_die "-var needs NAME=VALUE, got: $kv" }
    set n [string range $kv 0 [expr {$eq - 1}]]
    set v [string range $kv [expr {$eq + 1}] end]
    set ::$n $v
    __watch $n "given on command line (-var)"
}

## re-label watched keys actually set by the profile (value differs from the
## driver's own default) so the footer does not misattribute them
foreach k [dict keys $::sdce_watch] {
    if {[info exists ::sdce_opt(profile)] && [info exists ::$k]} {
        set d ""
        switch -- $k {
            OPT_STAGE             { set d dc }
            TIMING_CHK            { set d IO }
            sdc_mode              { set d func }
            RTL_DFT               { set d 0 }
            DESIGN_NAME           { set d "" }
            corner                { set d "" }
            synopsys_program_name { set d dc_shell }
        }
        if {[set ::$k] ne $d} {
            __watch $k "set by profile [file tail $::sdce_opt(profile)]"
        }
    }
}

## ---- header -----------------------------------------------------------------
__out "# ============================================================"
__out "# FLATTENED SDC - every variable, expression and proc already resolved"
__out "# entry   : $entry"
__out "# produced: sdc_eval_expand.tcl (tclsh evaluation, not textual copy)"
__out "#"
__out "# Every line is a real SDC command with concrete values. Origin is a"
__out "# trailing comment:   create_clock -name x -period 20.0 ... ;# file.tcl:35"
__out "# Lines starting with '#@@' are QC annotations, not SDC:"
__out "#   #@@ SOURCE / MISSING-SOURCE / ERROR / ASSUME / STUB"
__out "# ASSUME and ERROR entries are repeated in the footer."
__out "# ============================================================"

## ---- run --------------------------------------------------------------------
set rc [catch {source $entry} err]
if {$rc} {
    __out "#@@ ERROR $entry:0 :: $err"
    lappend ::sdce_err [list $entry 0 $err]
}

## ---- footer -----------------------------------------------------------------
__out "# ============================================================"
__out "# ASSUME - every value this generator had to decide, with the reason"
if {[dict size $::sdce_watch] == 0} {
    __out "#   (no driver default had to be used)"
} else {
    __out "# FLOW INPUTS in effect at the end of the run (final values):"
    foreach k [lsort [dict keys $::sdce_watch]] {
        set cur "(unset)"
        if {[info exists ::$k]} { set cur [set ::$k] }
        __out "#@@ ASSUME  $k = $cur :: [dict get $::sdce_watch $k]"
    }
}
foreach a $::sdce_assum {
    __out "#@@ ASSUME  [lindex $a 0] = [lindex $a 1] :: [lindex $a 2]"
}
__out "#"
__out "# MISSING-SOURCE - file not in this workspace (flow/tool may provide it)"
if {[llength $::sdce_miss] == 0} {
    __out "#   (none)"
} else {
    foreach m $::sdce_miss {
        __out "#@@ MISSING-SOURCE [lindex $m 0] (referenced from [file tail [lindex $m 1]]:[lindex $m 2])"
    }
}
__out "#"
__out "# ERROR - command that could not be evaluated; fill a profile entry"
if {[llength $::sdce_err] == 0} {
    __out "#   (none)"
} else {
    foreach e $::sdce_err {
        __out "#@@ ERROR [lindex $e 0]:[lindex $e 1] :: [lindex $e 2]"
    }
}
__out "#"
__out "# STUB - back-end command replaced by a tclsh stand-in (count@first use)"
foreach k [lsort [dict keys $::sdce_stubuse]] {
    lassign [dict get $::sdce_stubuse $k] cnt first
    __out "#@@ STUB  $k = $cnt@$first"
}
__out "#"
__out "# clocks discovered: [llength $::sdce_clocks]"
__out "# ============================================================"

set ncmd [expr {[llength $::sdce_assum] + [llength $::sdce_err]}]
close $out_fd

::sdce_orig_puts stderr "sdc_eval_expand: wrote $out_name"
::sdce_orig_puts stderr "  missing source files : [llength $::sdce_miss]"
::sdce_orig_puts stderr "  assumed values       : [llength $::sdce_assum]"
::sdce_orig_puts stderr "  unresolved commands  : [llength $::sdce_err]"
if {[llength $::sdce_err]} { ::sdce_orig_puts stderr "  -> fix them in a profile, then rerun" }

if {$::sdce_strict && [llength $::sdce_err]} { exit 1 }
exit 0
