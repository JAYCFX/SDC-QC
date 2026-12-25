#!/usr/bin/env tclsh
## ============================================================
## cs32k782_top SDC *evaluating* expander (v2)
## Actually EXECUTES the SDC scripts inside tclsh with stubbed
## tool commands. Every SDC command is printed with variables
## resolved to final numeric/text values. Plain 'set' commands
## are NOT printed. Origin is kept as a trailing comment.
##
## Assumptions / placeholders (also printed in output header):
##   OPT_STAGE=dc, TIMING_CHK=IO, sdc_mode=func, RTL_DFT=0,
##   FUNC_IO_MODE=Mode0_25pf_ss (all IO enabled)
##   corner dict F=1.0 / lib max_trans=5.0  (PLACEHOLDER)
##   interpolate_lut => setup_margin=0.05 hold_margin=0.02 (PLACEHOLDER)
##   jitter fallback 0.2 per clock (missing FUNC_find_clock_jitter.tcl)
##   hierarchy vars are readability placeholders (affect pin names only)
##   get_pins/get_cells/get_ports stubs resolve pin/port-like names;
##   get_clocks resolves against clocks created by the scripts.
##
## Usage: tclsh expand_sdc_eval.tcl [out_file]
## ============================================================

if {[llength $argv] >= 1} { set out_name [lindex $argv 0] } else { set out_name "cs32k782_top.func.evaluated.sdc" }
set out_fd [open $out_name w]

## -------- assumption registry --------
## every value we assume because the workspace does not define it is
## recorded here with a reason, and dumped in the output footer.
set ::__assum {}
proc __assume {what value reason} {
    lappend ::__assum [list $what $value $reason]
}

## environment the flow would set
set OPT_STAGE "fc"
__assume OPT_STAGE fc         "flow input; real run picks one of func.tcl:12-23"
set TIMING_CHK "IO"
__assume TIMING_CHK IO        "flow input; NOIO would false-path all IO"
set sdc_mode "func"
__assume sdc_mode func        "flow input; dft picks DFT_find_clock_jitter.tcl"
set RTL_DFT 0
__assume RTL_DFT 0            "flow input; if 1, after_scan_func.tcl is sourced"
set FUNC_IO_MODE "Mode0_25pf_ss"
__assume FUNC_IO_MODE Mode0_25pf_ss "flow input; selects qspi/i2s IO delay numbers"
set synopsys_program_name "dc_shell"
__assume synopsys_program_name dc_shell "flow input; pt_shell switches max_trans/uncertainty branch (decides set_max_transition type)"
set DESIGN_NAME "cs32k782_top"
set corner "ss_0p99v_125c"
__assume corner ss_0p99v_125c "flow input; corner name used to look up LUT/params"

## corner / LUT placeholders
set common_corner_params [dict create ss_0p99v_125c [dict create F 1.0 max_trans 5.0] ff_1p1v_0c [dict create F 1.0 max_trans 5.0]]
__assume {common_corner_params.F} 1.0 "FILE missing: ./common/common_scr/proc_obtain_max_tran_uncertainty_from_LUT.tcl provides the corner dict; not in workspace -> F=1.0"
__assume {common_corner_params.max_trans} 5.0 "FILE missing: same LUT proc file provides lib max_trans; not in workspace -> 5.0"
proc select_lut_array_name {corner tech} { return "lut_9T" }
__assume select_lut_array_name lut_9T "FILE missing: proc defined in proc_obtain_max_tran_uncertainty_from_LUT.tcl; not in workspace -> returns lut_9T"
proc interpolate_lut {dt ct lut} { return [list 0.05 0.02] }
__assume setup_margin 0.05 "FILE missing: interpolate_lut from proc_obtain_max_tran_uncertainty_from_LUT.tcl not found -> falls back 0.05"
__assume hold_margin 0.02 "FILE missing: interpolate_lut from proc_obtain_max_tran_uncertainty_from_LUT.tcl not found -> falls back 0.02"

## hierarchy placeholders
set AON_TOP_HIER "u_aon/"
__assume AON_TOP_HIER u_aon/ "NOT SET anywhere in workspace scripts (config-injected before func.tcl) -> placeholder, affects only pin path strings"
set SYSCTRL_TOP_HIER "u_sysctrl/"
__assume SYSCTRL_TOP_HIER u_sysctrl/ "NOT SET anywhere in workspace scripts -> placeholder"
set PERHSS_TOP_HIER "u_perh_gtm_top/u_perh/"
__assume PERHSS_TOP_HIER u_perh_gtm_top/u_perh/ "NOT SET anywhere in workspace scripts -> placeholder"
set HSM_TOP_HIER "u_hsm/"
__assume HSM_TOP_HIER u_hsm/ "NOT SET anywhere in workspace scripts -> placeholder"
set DSADC_HIER "u_perh2_top/"
__assume DSADC_HIER u_perh2_top/ "NOT SET anywhere in workspace scripts -> placeholder"
set VADC_HIER "u_perh1_top/"
__assume VADC_HIER u_perh1_top/ "NOT SET anywhere in workspace scripts -> placeholder"
set GPTIM_HIER "u_perh2_top/"
__assume GPTIM_HIER u_perh2_top/ "NOT SET anywhere in workspace scripts -> placeholder"
set GTM_TOP_HIER "u_perh_gtm_top/u_gtm/"
__assume GTM_TOP_HIER u_perh_gtm_top/u_gtm/ "NOT SET anywhere in workspace scripts -> placeholder"
set QSPI0_HIER "u_perh0_top/u_qspi0_top/"
__assume QSPI0_HIER u_perh0_top/u_qspi0_top/ "NOT SET anywhere in workspace scripts -> placeholder"
set QSPI1_HIER "u_perh0_top/u_qspi1_top/"
__assume QSPI1_HIER u_perh0_top/u_qspi1_top/ "NOT SET anywhere in workspace scripts -> placeholder"
set QSPI2_HIER "u_perh0_top/u_qspi2_top/"
__assume QSPI2_HIER u_perh0_top/u_qspi2_top/ "NOT SET anywhere in workspace scripts -> placeholder"
set QSPI3_HIER "u_perh0_top/u_qspi3_top/"
__assume QSPI3_HIER u_perh0_top/u_qspi3_top/ "NOT SET anywhere in workspace scripts -> placeholder"

## -------- output plumbing: keep original puts, suppress script noise --------
rename ::puts ::__orig_puts
proc puts {args} { return {} }
proc echo {args} { return {} }

## -------- clocks registry --------
set ::__clocks {}
proc all_clocks {} { return $::__clocks }
proc all_inputs {} { return {} }
proc all_outputs {} { return {} }

proc get_clocks {args} {
    set pat ""
    foreach a $args {
        if {[string match "-*" $a]} { continue }
        set pat $a
        break
    }
    set res {}
    foreach c $::__clocks {
        if {[string match $pat $c]} { lappend res $c }
    }
    return $res
}

proc get_pins {args} {
    set has_opt 0; set rest {}
    foreach a $args { if {[string match "-*" $a]} { set has_opt 1 } else { lappend rest $a } }
    if {$has_opt} { return {} }
    if {[llength $rest] == 0} { return {} }
    set obj [lindex $rest 0]
    if {$obj eq ""} { return {} }
    if {[string first "/" $obj] == -1} { return {} }
    return [list $obj]
}
proc get_ports {args} {
    set rest {}
    foreach a $args { if {![string match "-*" $a]} { lappend rest $a } }
    if {[llength $rest] == 0} { return {} }
    return $rest
}
proc get_cells {args} {
    set rest {}
    foreach a $args { if {![string match "-*" $a]} { lappend rest $a } }
    if {[llength $rest] == 0} { return {} }
    return [list [lindex $rest 0]]
}
proc filter {args} {
    set rest {}
    foreach a $args { if {![string match "-*" $a]} { lappend rest $a } }
    if {[llength $rest] == 0} { return {} }
    return [list [lindex $rest 0]]
}
proc get_attribute {args} {
    set rest {}
    foreach a $args { if {![string match "-*" $a]} { lappend rest $a } }
    if {[llength $rest] < 2} { return "" }
    return [string trimleft [lindex $rest 0] "\{\} "]
}
proc get_attr {args} {
    set rest {}
    foreach a $args { if {![string match "-*" $a]} { lappend rest $a } }
    if {[llength $rest] < 1} { return "" }
    return [lindex $rest 0]
}
proc foreach_in_collection {var coll body} {
    if {[llength $coll] == 0} { return "" }
    uplevel 1 [list foreach $var $coll $body]
}
proc add_to_collection {a b} { return [concat $a $b] }
proc remove_from_collection {a b} {
    set res {}
    foreach e $a { if {[lsearch -exact $b $e] == -1} { lappend res $e } }
    return $res
}
proc sizeof_collection {c} { return [llength $c] }
proc which {args} { return "" }
__assume {jitter(per clock)} 0.2 "FILE missing: FUNC_find_clock_jitter.tcl [which ...] resolves empty here, so func.tcl:107-115 takes its else branch -> jitter_*=0.2 is THE SCRIPT'S OWN fallback, not mine"
proc get_ports_of {args} { return {} }
__assume get_ports_of {} "tool command stub (unused by these scripts?)"

## -------- source interception: escape bus indices, eval per logical command
set ::__srcn 0
set ::__cur_source ""
set ::cur_lineno 1

proc __escape_busidx {txt} {
    set LB [format %c 91]
    set RB [format %c 93]
    set BS [format %c 92]
    set out ""
    set i 0
    set n [string length $txt]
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

## split file text into complete logical commands, keeping a start-line number
## for each. Handles: blank/comment lines, backslash continuations, brace
## blocks, bracket nesting, quotes, and ';' separators (via info complete).
proc __split_commands {txt} {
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
        set trimmed [string trim $buf]
        if {$trimmed eq ""} { set buf ""; continue }
        if {[string index $trimmed 0] eq "#"} { set buf ""; continue }
        lappend out [list $start $buf]
        set buf ""
    }
    return $out
}

rename ::source ::__orig_source
proc source {args} {
    global out_fd
    set target [lindex $args end]
    if {![file isfile $target]} {
        ::__orig_puts $out_fd "# ! DYNAMIC source target not in workspace (tool resolves at runtime): $target"
        return ""
    }
    ::__orig_puts $out_fd "# ============ SOURCE : $target ============"
    set fd [open $target r]
    set txt [read $fd]
    close $fd
    ## statically replace the literal [file dirname [file normalize [info script]]]
    ## with the real directory of THIS file (info script is meaningless at eval)
    set base [file dirname $target]
    regsub -all {\[file dirname \[file normalize \[info script\]\]\]} $txt $base txt
    set txt [__escape_busidx $txt]
    set ::__cur_source $target
    foreach cmd_rec [__split_commands $txt] {
        set start [lindex $cmd_rec 0]
        set body [lindex $cmd_rec 1]
        set ::cur_lineno $start
        if {[catch {uplevel #0 [list eval $body]} err]} {
            ::__orig_puts $out_fd "# !! ERROR at $target:$start : $err"
            return ""
        }
    }
    return ""
}

## -------- SDC command interception --------
proc eval_sdc {cmd args} {
    global out_fd
    set line $::cur_lineno
    if {$cmd eq "create_clock" || $cmd eq "create_generated_clock"} {
        ## register clock name so get_clocks/all_clocks resolve
        for {set i 0} {$i < [llength $args]} {incr i} {
            if {[lindex $args $i] eq "-name"} {
                set nm [lindex $args [expr {$i + 1}]]
                if {$nm ne "" && [lsearch -exact $::__clocks $nm] == -1} { lappend ::__clocks $nm }
                break
            }
        }
    }
    set src $::__cur_source
    set fname [file tail $src]
    set text [join $args " "]
    if {$line ne ""} {
        ::__orig_puts $out_fd "$cmd $text ;# $fname:$line"
    } else {
        ::__orig_puts $out_fd "$cmd $text"
    }
    return ""
}

foreach cmd {
    create_clock create_generated_clock
    set_clock_groups set_multicycle_path set_false_path
    set_input_delay set_output_delay
    set_clock_uncertainty remove_clock_uncertainty
    set_case_analysis
    set_max_transition set_clock_transition set_propagated_clock
    set_load set_input_transition
    set_disable_timing set_disable_clock_gating_check
    set_sense
} {
    interp alias {} $cmd {} eval_sdc $cmd
}

## -------- header --------
::__orig_puts $out_fd "# ============================================================"
::__orig_puts $out_fd "# CS32K782 TOP - EVALUATED SDC (all variables resolved to values)"
::__orig_puts $out_fd "# generated on 2026-12-25 (timestamp intentionally static)"
::__orig_puts $out_fd "#"
::__orig_puts $out_fd "# This file is directly source-able in dc_shell / pt_shell / fc_shell."
::__orig_puts $out_fd "# Every line is a real SDC command with concrete values; the"
::__orig_puts $out_fd "# provenance is appended as an inline comment:"
::__orig_puts $out_fd "#     create_clock -name clk_osc -period 20.0 ... ;# clock.tcl:35"
::__orig_puts $out_fd "# Plain 'set' statements are omitted by design."
::__orig_puts $out_fd "#"
::__orig_puts $out_fd "# ASSUMPTIONS / PLACEHOLDERS (not in workspace, replace for prod):"
::__orig_puts $out_fd "#   see the GENERATOR-DECIDED SETTINGS block at the END of this file"
::__orig_puts $out_fd "#   for every assumed value AND the reason (missing file/proc vs"
::__orig_puts $out_fd "#   unset in flow): F, max_trans, margins, jitter, hierarchy, ..."

## -------- run the real flow --------
source [file join [file dirname [file normalize [info script]]] cs32k782_top.func.tcl]

## -------- footer: generator-decided variables (guaranteed values) --------
::__orig_puts $out_fd "# ============================================================"
::__orig_puts $out_fd "# GENERATOR-DECIDED SETTINGS - every value assumed, with reason:"
::__orig_puts $out_fd "#   <item> = <value>   (<reason>)"
foreach a $::__assum {
    set what  [lindex $a 0]
    set value [lindex $a 1]
    set why   [lindex $a 2]
    ::__orig_puts $out_fd "#   $what = $value   ($why)"
}
::__orig_puts $out_fd "#"
::__orig_puts $out_fd "# PERIOD VALUE EXAMPLES under these settings:"
::__orig_puts $out_fd "#   40MHz -> [set ::40M_period] ns"
::__orig_puts $out_fd "#   303MHz -> [set ::303M_period] ns"
::__orig_puts $out_fd "#   35MHz -> [set ::35M_period] ns"
::__orig_puts $out_fd "# ============================================================"

close $out_fd
::__orig_puts stderr "done. evaluated SDC -> $out_name"
