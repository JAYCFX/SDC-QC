#!/usr/bin/tclsh

# ==================== setting section ====================
# F factor and max transition & corner relationship
set common_corner_params {
      tc  {F 0.184   max_trans 0.980}
      bc  {F 0.136   max_trans 0.630}
      ff  {F 0.136   max_trans 0.630}
      ml  {F 0.153   max_trans 0.752}
      ss  {F 0.267   max_trans 1.398}
      wc  {F 0.267   max_trans 1.398}
      wl {F 0.247   max_trans 1.920}
      WL_0p99v {F 0.247   max_trans 1.920}
      WL_0p90v {F 0.247   max_trans 1.920}
	  WC_0p90v {F 0.267   max_trans 1.398}
	  WC_0p99v {F 0.267   max_trans 1.398}
	  BC_1p21v {F 0.136   max_trans 0.630}
	  TT_1p10v {F 0.184   max_trans 1.000}
	  ML_1p21v {F 0.153   max_trans 0.752}
  }


# find index range
set clock_transition_range [list 0.1 0.2 0.3 0.4 0.5 0.6 0.8 1.0 1.2 1.4] ;# 10 clock transition
set data_transition_range [list 0.1 0.2 0.4 0.6 0.8 1.0 1.2 1.4 1.6 2.0 2.4 2.8] ;# 12 data transition
set data_ocv_transition_range [list 0.2 0.3 0.4 0.5 0.6 0.8 1.0 1.5 2.0 2.2 2.3 2.4 2.5]

# define lookup array of margin(clock_trans,data_tran setup_margin hold_margin)
source -e -v [file dirname [file normalize [info script]]]/lut.tcl

# ==================== function define ====================

# select lookup table name
proc select_lut_array_name {corner Track} {
    global lut_9T_ss lut_9T_ff lut_12T_ss lut_12T_ff
    
    set array_name ""
    
    if {$Track eq "9T"} {
        if {$corner eq "ss"} {
            set array_name "lut_9T_ss"
        } elseif {[regexp "1p21v" $corner] || $corner eq "ff" || $corner eq "bc" || $corner eq "ml"} {
            set array_name "lut_9T_ff"
        } elseif {[regexp "0p99v" $corner] || [regexp "0p90v" $corner] || $corner eq "wc" || $corner eq "wl"} {
            # for wc/wl，use ss LUT as default
            set array_name "lut_9T_ss"
        } else {
			set array_name "lut_9T_tt"
		}
    } elseif {$Track eq "12T"} {
        if {$corner eq "ss"} {
            set array_name "lut_12T_ss"
        } elseif {$corner eq "BC_1p21v" || $corner eq "ML_1p21v" || $corner eq "ff" || $corner eq "ml"} {
            set array_name "lut_12T_ff"
        } elseif {$corner eq "WL_0p99v" || $corner eq "WC_0p99v" || $corner eq "wc" || $corner eq "wl"} {
            # for wc/wl，use ss LUT as default
            set array_name "lut_12T_ss"
        } else {
			set array_name "lut_12T_tt"
		}
    }
    
    if {$array_name eq ""} {
        error "can't find matched LUT: corner=$corner, Track=$Track"
    }
    
    # verify array exist
    upvar #0 $array_name lut_array
    if {![array exists lut_array]} {
        error "find LUT '$array_name' is not exist"
    }
    
    return $array_name
}
proc select_ocv_lut_array_name {Track} {
    global lut_12T_ocv lut_9T_ocv
    set ocv_array_name ""
    if {$Track eq "9T"} {
      set ocv_array_name "lut_9T_ocv"  
    } elseif {$Track eq "12T"} {
			set ocv_array_name "lut_12T_ocv"
    }
    
    if {$ocv_array_name eq ""} {
        error "can't find matched ocv LUT:Track=$Track"
    }
    # verify array exist
    upvar #0 $ocv_array_name ocv_lut_array
    if {![array exists ocv_lut_array]} {
        error "find ocv LUT '$ocv_array_name' is not exist"
    }
    
    return $ocv_array_name
}
# find lookup name proc and return setup&hold margin
proc interpolate_lut {data_trans clock_trans lut_array_name} {
    upvar #0 $lut_array_name lut
    global data_transition_range clock_transition_range
    
    # find data index with closet transition
    set data_idx 0
    set min_data_diff 1e9
    for {set i 0} {$i < [llength $data_transition_range]} {incr i} {
        set diff [expr {abs($data_trans - [lindex $data_transition_range $i])}]
        if {$diff < $min_data_diff} {
            set min_data_diff $diff
            set data_idx $i
        }
    }
    
    # find clock index with closet transition
    set clock_idx 0
    set min_clock_diff 1e9
    for {set i 0} {$i < [llength $clock_transition_range]} {incr i} {
        set diff [expr {abs($clock_trans - [lindex $clock_transition_range $i])}]
        if {$diff < $min_clock_diff} {
            set min_clock_diff $diff
            set clock_idx $i
        }
    }
    
    # bulit key and find lut
    set key "$clock_idx,$data_idx"
    
    if {[info exists lut($key)]} {
        return $lut($key)
    } else {
        # try find the closet useful key
        set closest_key ""
        set min_key_diff 1e9
        foreach existing_key [array names lut] {
            lassign [split $existing_key ,] existing_clock_idx existing_data_idx
            set key_diff [expr {abs($data_idx - $existing_data_idx) + abs($clock_idx - $existing_clock_idx)}]
            if {$key_diff < $min_key_diff} {
                set min_key_diff $key_diff
                set closest_key $existing_key
            }
        }
        
        if {$closest_key ne ""} {
            puts "use closest key: $closest_key (ori key: $key)"
            return $lut($closest_key)
        } else {
            return {0.1 0.08} ;# default value
        }
    }
}

proc interpolate_ocv_lut {data_trans ocv_lut_array_name} {
		upvar #0 $ocv_lut_array_name ocv_lut
		global data_ocv_transition_range
		
		set i 0
		while {$i < [expr [llength $data_ocv_transition_range]+1]} {
				if {$data_trans > [lindex $data_ocv_transition_range $i]} {
						incr i
						} else {
								set data_trans0 [lindex $data_ocv_transition_range $i]
								break
								}
				}
				return $ocv_lut($data_trans0)

		}
# handle single clock
proc process_single_clock {clock} {
    global common_corner_params corner Track period_margin minimum_period
    
    set name [dict get $clock name]
    set period [dict get $clock period]
    #set corner [dict get $clock corner]
    #set Track [dict get $clock Track]
    
    set base_params [dict get $common_corner_params $corner]
    set F [dict get $base_params F]
    set lib_max_trans [dict get $base_params max_trans]
    
    # 4. calculate data/clock transition（share calc logic）
    set data_trans [expr {$period * $F}]
	set ocv_data_trans [expr $minimum_period * $F * $period_margin]
    set clock_trans [expr {$data_trans / 2.0}]
    
    # apply lib max transition constraint
    set max_data_transition [expr {min($data_trans, $lib_max_trans)}]
    set max_clock_transition [expr {min($clock_trans, $lib_max_trans)}]
	set min_ocv_transition [expr {min($ocv_data_trans, $lib_max_trans)}]

      
    # select lut
    set lut_ref [select_lut_array_name $corner $Track]
	set ocv_lut_ref [select_ocv_lut_array_name $Track]
    
    # obtain setup and hold margin from lut
    set margins [interpolate_lut $max_clock_transition $max_data_transition $lut_ref]
	set min_ocv_value [interpolate_ocv_lut $min_ocv_transition $ocv_lut_ref]
	set ocv_value [interpolate_ocv_lut $max_data_transition $ocv_lut_ref]

    set setup_margin [lindex $margins 0]
    set hold_margin [lindex $margins 1]
	set ocv_setup_margin [expr ([lindex $ocv_value 1] - [lindex ${min_ocv_value} 1])*$period/100]
	set ocv_hold_margin  [expr ([lindex $ocv_value 0] - [lindex ${min_ocv_value} 0])*$period/100]
    
    # update clock dict
    dict set clock F_factor $F
    dict set clock max_data_transition $max_data_transition
    dict set clock max_clock_transition $max_clock_transition
    dict set clock setup_margin $setup_margin
    dict set clock hold_margin $hold_margin
    dict set clock lut_reference $lut_ref
	dict set clock ocv_setup_margin $ocv_setup_margin
	dict set clock ocv_hold_margin $ocv_hold_margin
    
    return $clock
}

# handle all clock
proc process_all_clocks {clocks} {
    set processed_clocks {}
    set clock_count 0
    
    foreach clock $clocks {
        incr clock_count
        set name [dict get $clock name]
        puts "is handling clock $clock_count: $name"
        
        if {[catch {
            set processed_clock [process_single_clock $clock]
            lappend processed_clocks $processed_clock
            puts "  done: $name"
        } error_msg]} {
            puts "  error handle clock $name: $error_msg"
        }
    }
    
    return $processed_clocks
}

# show clock results
proc display_clock_results {clocks} {
	global corner Track
    puts "\n=== clock handle results ==="
    puts [format "%-12s %-8s %-6s %-6s %-8s %-8s %-8s %-8s %-8s %-8s" \
          "Name" "Period" "Corner" "Type" "DataTran" "ClkTran" "Setup" "Hold" "ocv_setup" "ocv_hold"]
    puts [string repeat "-" 100]
    
    foreach clock $clocks {
        set name [dict get $clock name]
        set period [dict get $clock period]
        set data_tran [format "%.3f" [dict get $clock max_data_transition]]
        set clock_tran [format "%.3f" [dict get $clock max_clock_transition]]
        set setup [format "%.3f" [dict get $clock setup_margin]]
        set hold [format "%.3f" [dict get $clock hold_margin]]
		set ocv_setup [format "%.3f" [dict get $clock ocv_setup_margin]]
		set ocv_hold [format "%.3f" [dict get $clock ocv_hold_margin]]
        
        puts [format "%-12s %-8s %-6s %-6s %-8s %-8s %-8s %-8s %-8s %-8s" \
              $name $period $corner $Track $data_tran $clock_tran $setup $hold $ocv_setup $ocv_hold]
    }
}

# save as CSV file
proc export_to_csv {clocks filename} {
	global corner Track
    set file [open $filename w]
    puts $file "Clock Name,Period,Corner,Cell Track,F Factor,Max Data Transition,Max Clock Transition,Setup Margin,Hold Margin,Ocv Setup Margin,Ocv Hold Margin,LUT Reference"
    
    foreach clock $clocks {
        set name [dict get $clock name]
        set period [dict get $clock period]
        set F_factor [dict get $clock F_factor]
        set data_tran [dict get $clock max_data_transition]
        set clock_tran [dict get $clock max_clock_transition]
        set setup [dict get $clock setup_margin]
        set hold [dict get $clock hold_margin]
        set lut_ref [dict get $clock lut_reference]
		set ocv_setup_margin [dict get $clock ocv_setup_margin]
		set ocv_hold_margin [dict get $clock ocv_hold_margin]
        
        puts $file "$name,$period,$corner,$Track,$F_factor,$data_tran,$clock_tran,$setup,$hold,$ocv_setup_margin,$ocv_hold_margin,$lut_ref"
    }
    
    close $file
    puts "data has saved: $filename"
}

# obtain special clock margin
proc get_clock_margins {clocks clock_name} {
    foreach clock $clocks {
        if {[dict get $clock name] eq $clock_name} {
            return [list [dict get $clock setup_margin] [dict get $clock hold_margin]]
        }
    }
    error "cant find clock: $clock_name"
}

# obtain max data transition in all clocks (used for ocv)
proc get_max_data_transition {clocks} {
		set max_data_tran 0

		foreach clock $clocks {
				if {[dict exist $clock max_data_transition]} {
						set data_tran [dict get $clock max_data_transition]
						if {$data_tran > $max_data_tran} {
								set max_data_tran $data_tran
								}
						}
				}
		return $max_data_tran
		}



# ==================== main program ====================

# clock data example
#set clocks {
#    {name clk_cpu period 3.3}
#    {name clk_mem period 10}
#    {name clk_io period 8}
#    {name clk_dsp period 5.6}
#}
#
#puts "begin handle clock..."
#set processed_clocks [process_all_clocks $clocks]
#
## show results
#display_clock_results $processed_clocks
#
## save as to SV
#export_to_csv $processed_clocks "clock_margins_${corner}_${Track}.csv"
#
#
## example:obtain special clock's margin
#if {[catch {
#    set cpu_margins [get_clock_margins $processed_clocks "clk_cpu"]
#    puts "\n clk_cpu's Margin - Setup: [lindex $cpu_margins 0], Hold: [lindex $cpu_margins 1]"
#} error_msg]} {
#    puts "obtain special clock margin has error: $error_msg"
#}
#
#puts "\n Handle done. Total handled [llength $processed_clocks] clocks."
### obtain max data transition in all clock
#
#set max_data_tran_for_ocv [get_max_data_transition $processed_clocks]
#puts "max_data_tran_for_ocv is $max_data_tran_for_ocv; corner is $corner ; Track is $Track"
