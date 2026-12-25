## ============================================================================
## sdc_tool_stub.tcl  --  tclsh stand-ins for EDA tool commands
##
## Purpose: let a real SDC script run inside plain tclsh so that every
## variable / expression / proc gets evaluated for real. The tool commands
## (get_pins, get_clocks, all_clocks, filter, ...) are replaced by stubs that
## return *string values* instead of collections. That is enough to resolve
## periods, uncertainty numbers, pin names and option strings.
##
## Loaded by sdc_eval_expand.tcl BEFORE puts is silenced.
## Do not source this in dc_shell / pt_shell / fc_shell.
##
## Every stub records how often (and where) it was used, so the driver can
## report which parts of the flattened file depend on stub behaviour.
## ============================================================================

proc sdce_track {name} {
    if {[info exists ::sdce_stubuse]} {
        set where "$::sdce_cur_src:$::sdce_cur_lin"
        if {[dict exists $::sdce_stubuse $name]} {
            lassign [dict get $::sdce_stubuse $name] cnt first
            dict set ::sdce_stubuse $name [list [expr {$cnt + 1}] $first]
        } else {
            dict set ::sdce_stubuse $name [list 1 $where]
        }
    }
    return ""
}

## ---------------------------------------------------------------------------
## clock registry: create_clock / create_generated_clock register the -name
## so that get_clocks / all_clocks can resolve later references.
## ---------------------------------------------------------------------------
proc __sdce_register_clock {args} {
    for {set i 0} {$i < [llength $args]} {incr i} {
        if {[lindex $args $i] eq "-name"} {
            set nm [lindex $args [expr {$i + 1}]]
            if {$nm ne "" && [lsearch -exact $::sdce_clocks $nm] < 0} {
                lappend ::sdce_clocks $nm
            }
            return ""
        }
    }
    return ""
}

proc all_clocks {}                 { sdce_track all_clocks;                return $::sdce_clocks }
proc get_clocks {args} {
    sdce_track get_clocks
    set pats {}
    set opts 0
    foreach a $args {
        if {[string match "-*" $a]} { set opts 1; continue }
        lappend pats $a
    }
    if {[llength $pats] == 0} { return $::sdce_clocks }
    set res {}
    foreach p $pats {
        foreach c $::sdce_clocks {
            if {[string match $p $c] && [lsearch -exact $res $c] < 0} { lappend res $c }
        }
    }
    return $res
}

proc all_inputs {}  { sdce_track all_inputs;  return {} }
proc all_outputs {} { sdce_track all_outputs; return {} }
proc all_registers {args} { sdce_track all_registers; return {} }
proc all_clocks_list {} { return $::sdce_clocks }

## ---------------------------------------------------------------------------
## object queries: return the object name itself so pin/port paths survive
## ---------------------------------------------------------------------------
proc __sdce_first_nonopt {args} {
    foreach a $args {
        if {![string match "-*" $a] && $a ne ""} { return $a }
    }
    return ""
}

proc get_pins {args} {
    sdce_track get_pins
    ## options that take a pattern argument of their own
    set rest {}
    set skip 0
    foreach a $args {
        if {$skip} { set skip 0; continue }
        if {[string match "-*" $a]} {
            if {$a eq "-of" || $a eq "-of_objects" || $a eq "-filter" || $a eq "-regexp"} { set skip 1 }
            continue
        }
        lappend rest $a
    }
    if {[llength $rest] == 0} { return {} }
    set obj [lindex $rest 0]
    if {$obj eq ""} { return {} }
    if {[string first "/" $obj] < 0} { return {} }
    return [list $obj]
}

proc get_ports {args} {
    sdce_track get_ports
    set rest {}
    set skip 0
    foreach a $args {
        if {$skip} { set skip 0; continue }
        if {[string match "-*" $a]} {
            if {$a eq "-filter" || $a eq "-of" || $a eq "-of_objects"} { set skip 1 }
            continue
        }
        lappend rest $a
    }
    if {[llength $rest] == 0} { return {} }
    return $rest
}

proc get_cells {args} {
    sdce_track get_cells
    set rest {}
    set skip 0
    foreach a $args {
        if {$skip} { set skip 0; continue }
        if {[string match "-*" $a]} {
            if {$a eq "-filter" || $a eq "-of" || $a eq "-of_objects" || $a eq "-hier"} { continue }
            set skip 1
            continue
        }
        lappend rest $a
    }
    if {[llength $rest] == 0} { return {} }
    return [list [lindex $rest 0]]
}

proc get_nets {args}   { sdce_track get_nets;   set o [__sdce_first_nonopt {*}$args]; if {$o eq ""} {return {}}; return [list $o] }
proc get_nets_list {args} { return [get_nets {*}$args] }

proc filter {args} {
    sdce_track filter
    set rest {}
    set skip 0
    foreach a $args {
        if {$skip} { set skip 0; continue }
        if {[string match "-*" $a]} {
            if {$a eq "-regexp" || $a eq "-filter"} { set skip 1 }
            continue
        }
        lappend rest $a
    }
    if {[llength $rest] == 0} { return {} }
    set coll [lindex $rest 0]
    return $coll
}

proc get_attribute {args} {
    sdce_track get_attribute
    set rest {}
    foreach a $args { if {![string match "-*" $a]} { lappend rest $a } }
    if {[llength $rest] < 2} { return "" }
    set obj [lindex $rest 0]
    set att [lindex $rest 1]
    ## "sources" of a clock: return the master name so -source keeps a value
    if {$att eq "sources"} { return [lindex $obj 0] }
    return [string trimleft $obj "\{\} "]
}

proc get_attr {args} {
    sdce_track get_attr
    set rest {}
    foreach a $args { if {![string match "-*" $a]} { lappend rest $a } }
    if {[llength $rest] < 1} { return "" }
    return [lindex $rest 0]
}

proc list_attributes {args} { sdce_track list_attributes; return {} }

proc foreach_in_collection {var coll body} {
    sdce_track foreach_in_collection
    if {[llength $coll] == 0} { return "" }
    uplevel 1 [list foreach $var $coll $body]
}

proc add_to_collection {a b} { sdce_track add_to_collection; return [concat $a $b] }
proc remove_from_collection {a b} {
    sdce_track remove_from_collection
    set res {}
    foreach e $a { if {[lsearch -exact $b $e] < 0} { lappend res $e } }
    return $res
}
proc sizeof_collection {c}  { sdce_track sizeof_collection; return [llength $c] }
proc compare_collections {args} { sdce_track compare_collections; return 0 }
proc index_collection {c i} { sdce_track index_collection; return [lindex $c $i] }
proc query_objects {args}   { sdce_track query_objects; return {} }

proc which {args} { sdce_track which; return "" }
proc get_ports_of {args} { sdce_track get_ports_of; return {} }
proc current_design {args} { sdce_track current_design; return $::DESIGN_NAME }
proc get_libs {args} { sdce_track get_libs; return {} }
proc get_designs {args} { sdce_track get_designs; return {} }
proc get_lib_cells {args} { sdce_track get_lib_cells; return {} }
proc report_clock {args} { sdce_track report_clock; return "" }
proc redirect {args} { return "" }
proc date {args} { return "2026-01-01" }

## ---------------------------------------------------------------------------
## commands whose output we do not care about, but which must not abort a run
## ---------------------------------------------------------------------------
foreach __c {current_instance set_units set_operating_conditions
             set_wire_load_mode set_wire_load_model set_wire_load_selection_group
             set_driving_cell set_propagated_clock_link
             read_sdc read_verilog read_ddc link link_design elaborate
             set_tlu_plus_files set_parasitic_parameters
             remove_input_delay remove_output_delay remove_propagated_clock
             group_path set_timing_derate set_clock_latency set_data_check
             set_max_fanout set_max_capacitance set_max_area
             set_clock_sense set_clock_gating_check set_ideal_network
             set_annotated_check set_min_delay set_max_delay
             set_bus_skew set_clock_groups_exclusive} {
    proc ::$__c args [list sdce_track $__c]
}
unset __c
