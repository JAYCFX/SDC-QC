#!/usr/bin/env tclsh
## ============================================================
## cs32k782_top SDC source-expander
## Emits a single flattened file containing the exact text stream
## a Synopsys tool (dc_shell / pt_shell / fc_shell) reads when
## "source cs32k782_top.func.tcl" is executed:
##   - every physical line is preserved
##   - continuation lines ('\' at end) are kept as-is
##   - a command that STARTS (after whitespace) with 'source' is
##     expanded recursively; its source statement becomes a '#'
##     banner with original file:line
##   - everything else is emitted verbatim, line by line
##
## Statically resolved source targets:
##   [file dirname [file normalize [info script]]]  -> directory of
##                 the file containing the source command
##   ${DESIGN_NAME}                                  -> cs32k782_top
##   ./xxx ... -> joined relative to the containing file dir
##
## Targets only resolvable at runtime ([which ...], shared LUT proc,
## after_scan_func.tcl) are emitted as SOURCE-DYNAMIC banners.
##
## Usage:
##   tclsh expand_sdc_sources.tcl [top_file] [out_file]
## ============================================================

set top_file [expr {[llength $argv] >= 1 ? [lindex $argv 0] : "cs32k782_top.func.tcl"}]
set out_name [expr {[llength $argv] >= 2 ? [lindex $argv 1] : "cs32k782_top.func.source_dump.sdc"}]

proc die {msg} {
    puts stderr "$msg"
    exit 1
}

## -------- resolve a leading 'source' argument to a path ("" if none) --------
proc resolve_source {body base} {
    set t [string trimleft $body]
    if {[regexp {^source( |$)} $t] != 1} { return "" }
    set arg [string range $t [string length "source"] end]
    set arg [string trimleft $arg]
    ## strip flags -e / -v appearing as the FIRST word (repeat until non-flag)
    while {1} {
        if {[regexp {^-[ev]( |$)} $arg]} {
            if {![regexp {^-[ev]( |$)(.*)$} $arg -> __r1 rest]} { break }
            set arg [string trimleft $rest]
        } else {
            break
        }
    }
    if {$arg eq ""} { return "" }
    ## take the first whitespace-delimited "word", but if it begins with '['
    ## consume through the matching close bracket (bracket-depth aware)
    set w ""
    set len [string length $arg]
    set idx 0
    set depth 0
    ## take the first whitespace-delimited "word", but if it begins with '['
    ## consume through the matching close bracket (bracket-depth aware)
    set w ""
    set len [string length $arg]
    set idx 0
    set depth 0
    set LB [format %c 91]
    set RB [format %c 93]
    while {$idx < $len} {
        set c [string index $arg $idx]
        if {[string equal $c $LB]} { incr depth }
        if {[string equal $c $RB]} { incr depth -1 }
        if {[string equal $depth 0] && ([string equal $c " "] || [string equal $c "\t"])} { break }
        append w $c
        incr idx
    }
    if {$w eq ""} { return "" }
    ## substitute the literal [file dirname [file normalize [info script]]]
    regsub -all {\[file dirname \[file normalize \[info script\]\]\]} $w $base w
    regsub -all {\$\{DESIGN_NAME\}} $w "cs32k782_top" w
    if {[string range $w 0 1] eq "./"} {
        set w [file join $base [string range $w 2 end]]
    }
    return $w
}

## -------- expand a file, recursive; write everything to channel $out --------
proc expand_file {fpath base out} {
    global source_count
    set fd [open $fpath r]
    set lines [split [read $fd] "\n"]
    close $fd
    set n [llength $lines]

    set i 0
    while {$i < $n} {
        set start_ln [expr {$i + 1}]
        set l [lindex $lines $i]

        ## merge continuation lines (only to judge whether the cmd is 'source')
        set logical $l
        set cont [string match "*\\" $logical]
        set j $i
        while {$cont} {
            incr j
            set nx [lindex $lines $j]
            append logical "\n" $nx
            set cont [string match "*\\" $nx]
        }
        set end_ln [expr {$j + 1}]

        set target [resolve_source $logical $base]
        if {$target ne ""} {
            incr source_count
            puts $out "## >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
            puts $out "## source at $fpath:$start_ln"
            puts $out "##     [string trim [lindex [split $logical "\n"] 0]]"
            if {[file isfile $target]} {
                puts $out "## expanding: $target"
                puts $out "## >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
                expand_file $target [file dirname $target] $out
            } else {
                puts $out "## SOURCE-DYNAMIC (resolved as far as possible, tool resolves at runtime):"
                puts $out "##     $target"
                puts $out "## >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
            }
            set i [expr {$j + 1}]
            continue
        }

        ## plain command/comment/blank: emit physical lines verbatim
        puts $out "## -------- $fpath:$start_ln-$end_ln (verbatim) --------"
        for {set k $i} {$k <= $j} {incr k} {
            puts $out [lindex $lines $k]
        }
        set i [expr {$j + 1}]
    }
}

## -------- main --------
if {![file isfile $top_file]} { die "cannot open entry file: $top_file" }
set top_abs [file normalize $top_file]
set out_fd [open $out_name w]
proc SQ {x} { return $x }

puts $out_fd "## ============================================================"
puts $out_fd "## FLATTENED SOURCE-STREAM OF: $top_abs"
puts $out_fd "## every line below is exactly what the tool reads (in order);"
puts $out_fd "## \${var}/[SQ cmd] remain unexpanded because only the tool can"
puts $out_fd "## resolve them; source commands are expanded recursively."
puts $out_fd "## ============================================================"

set source_count 0
expand_file $top_abs [file dirname $top_abs] $out_fd

close $out_fd
puts stderr "done: expanded $source_count nested source command(s) -> $out_name"
