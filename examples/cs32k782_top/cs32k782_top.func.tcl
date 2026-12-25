######################################################################
# Project:cs32k782 Author:chengzc
######################################################################

##-------------------------------------------------------------------
## define proc 
##-------------------------------------------------------------------
source ./common/common_scr/proc_obtain_max_tran_uncertainty_from_LUT.tcl
##-------------------------------------------------------------------
## variable setting
##-------------------------------------------------------------------
switch -glob -- $OPT_STAGE {
		"dc" {set period_margin 0.80;set timing_margin 0.03;set cts_skew 0.1}
		"fc_nonphy" {set period_margin 0.80;set timing_margin 0.03;set cts_skew 0.1}
		"dct" {set period_margin 0.85;set timing_margin 0.03;set cts_skew 0.1}   
		"fc" {set period_margin 0.85;set timing_margin 0.03;set cts_skew 0.1}   
		"pre_sta" {set period_margin 0.95;set timing_margin 0.02;set cts_skew 0.1}
		"pre_placeopt" {set period_margin 0.95;set timing_margin 0.02;set cts_skew 0.1}
		"post_cts" {set period_margin 0.95;set timing_margin 0.02;set cts_skew 0}
		"post_sta" {set period_margin 1.00;set timing_margin 0.01;set cts_skew 0}
}

## look up the max transition and setup/hold margin 
set minimum_period [expr $period_margin * (1000/300)]
set lut_ref [select_lut_array_name $corner 9T]
set base_params [dict get $common_corner_params $corner]
set F [dict get $base_params F]
set lib_max_trans [dict get $base_params max_trans]
set data_trans [expr {$minimum_period * $F}]
set clock_trans [expr {$data_trans / 2.0}]
set max_data_transition [expr {min($data_trans, $lib_max_trans)}]
set max_clock_transition [expr {min($clock_trans, $lib_max_trans)}]

set margins [interpolate_lut $max_data_transition $max_clock_transition $lut_ref]
set setup_margin [lindex $margins 0]
set hold_margin  [lindex $margins 1]
##-------------------------------------------------------------------
## create clock
##-------------------------------------------------------------------
source -e -v [file dirname [file normalize [info script]]]/${DESIGN_NAME}.func.clock.tcl
##-------------------------------------------------------------------
## clock group
##-------------------------------------------------------------------
source -e -v [file dirname [file normalize [info script]]]/${DESIGN_NAME}.func.clock.group.tcl

##-------------------------------------------------------------------
## input & output delay
##-------------------------------------------------------------------
source -e -v [file dirname [file normalize [info script]]]/${DESIGN_NAME}.IO_constraint.tcl
if {$TIMING_CHK == "NOIO"} {
	set all_clock_inputs ""
	foreach_in_collection clock [ all_clocks ] {
	  foreach_in_collection source [ get_attribute $clock sources ] {
	    set all_clock_inputs [ add_to_collection $all_clock_inputs $source ]
	  }
	}
	set all_data_inputs [ remove_from_collection [ all_inputs ] $all_clock_inputs ]
	set all_data_outputs [ remove_from_collection [ all_outputs ] $all_clock_inputs ]
	
	
	set_false_path -from $all_data_inputs
	set_false_path -to $all_data_outputs
}

##-------------------------------------------------------------------
## case analysis
##-------------------------------------------------------------------
source -e -v [file dirname [file normalize [info script]]]/${DESIGN_NAME}.func.case.tcl

##-------------------------------------------------------------------
## timing exception
##-------------------------------------------------------------------
source -e -v [file dirname [file normalize [info script]]]/${DESIGN_NAME}.func.timing_excep.tcl

##-------------------------------------------------------------------
## set_max_transition 
##-------------------------------------------------------------------
if {$synopsys_program_name == "pt_shell"} {
	puts "SDC-INFO: max_data_transition is $max_data_transition,max clock_transition is $max_clock_transition"
	set_max_transition $max_data_transition  [all_clocks] -data_path
	set_max_transition $max_clock_transition [all_clocks] -clock_path
} else {
	puts "SDC-INFO: max_data_transition is $max_data_transition,max clock_transition is $max_clock_transition"
	set_max_transition [expr $max_data_transition -0.2] [all_clocks] -data_path
	set_max_transition [expr $max_clock_transition-0.1] [all_clocks] -clock_path

}

##-------------------------------------------------------------------
## set_clock_transition 
##-------------------------------------------------------------------
if {$OPT_STAGE != "post_sta"} {
	set_clock_transition $max_clock_transition [remove_from_collection [all_clocks] [get_clocks *vir* -quiet]];#minimum clock transition
} else {
	set_propagated_clock [all_clocks]
}
						
##-------------------------------------------------------------------
## timing uncertainty
##-------------------------------------------------------------------
if {${sdc_mode}=="func"} {
		set find_jitter_file FUNC_find_clock_jitter.tcl
} else {
		set find_jitter_file DFT_find_clock_jitter.tcl
}

if {[file exist [which $find_jitter_file]]} {
		source -e -v [which $find_jitter_file]
} else {
		foreach_in_collection clk [all_clocks] {
				set clk_name [get_attr $clk full_name]
				set jitter_$clk_name 0.2
		}
}

## clock_uncertainty setting
foreach_in_collection ck [all_clocks] {
		set ck_name [get_attr $ck full_name]
		set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_$ck_name] + ${timing_margin}] [get_clocks $ck_name]
		set_clock_uncertainty -hold  [expr $hold_margin + ${timing_margin}] [get_clocks $ck_name]
		puts "SDC-INFO:set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_$ck_name] + ${timing_margin}] \[get_clocks $ck_name\]"
		puts "SDC-INFO:set_clock_uncertainty -hold  [expr $hold_margin  + ${timing_margin}] \[get_clocks $ck_name\]"
		
		## for non-50% waveform clock uncertainty
#		if {[regexp "i3c.*_sclk_in.*" $ck_name]} {
#			set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_$ck_name] + ${timing_margin} + [expr 0.1 * ${12.5M_period}]] -rise_from $ck_name -fall_to $ck_name
#			set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_$ck_name] + ${timing_margin} + [expr 0.1 * ${12.5M_period}]] -fall_from $ck_name -rise_to $ck_name
#			puts "SDC-INFO:set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_$ck_name] + ${timing_margin} + [expr 0.1 * ${12.5M_period}]] -rise_from $ck_name -fall_to $ck_name"
#			puts "SDC-INFO:set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_$ck_name] + ${timing_margin} + [expr 0.1 * ${12.5M_period}]] -fall_from $ck_name -rise_to $ck_name"
#		} elseif {[regexp "i3c.*_sda" $ck_name]} {
#			set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_$ck_name] + ${timing_margin} + [expr 0.0625 * ${12.5M_period}]] -rise_from $ck_name -fall_to $ck_name
#			set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_$ck_name] + ${timing_margin} + [expr 0.0625 * ${12.5M_period}]] -fall_from $ck_name -rise_to $ck_name
#			puts "SDC-INFO:set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_$ck_name] + ${timing_margin} + [expr 0.0625 * ${12.5M_period}]] -rise_from $ck_name -fall_to $ck_name"
#			puts "SDC-INFO:set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_$ck_name] + ${timing_margin} + [expr 0.0625 * ${12.5M_period}]] -fall_from $ck_name -rise_to $ck_name"
#		}
}
## uncertainty compensate frequency(140M-->100M),due clk_backup and releated clock worked with 100M in some case
#remove_clock_uncertainty [get_clocks "clk_wcan_core_backup  clk_geth_ptp_backup clk_qspi_backup gtim_clk_backup"] -setup
#set period_uncertainty1 [expr ${140M_period} - ${100M_period}]
#set period_uncertainty2 [expr ${140M_period}*2 - ${100M_period}*2]
#set period_uncertainty50 [expr ${140M_period}*50 - ${100M_period}*50]
#set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_clk_wcan_core_backup] + ${timing_margin} + $period_uncertainty2] 	-from [get_clocks clk_wcan_core_backup] -to [get_clocks clk_wcan_core_backup];#divide 2
#set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_clk_wcan_core_backup] + ${timing_margin} + $period_uncertainty1] 	-from [get_clocks clk_backup] -to [get_clocks clk_wcan_core_backup];#divide 1
#set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_clk_backup] + ${timing_margin} + $period_uncertainty1] 	-from [get_clocks clk_wcan_core_backup] -to [get_clocks clk_backup];#divide 1
#set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_clk_geth_ptp_backup] + ${timing_margin} + $period_uncertainty1] [get_clocks clk_geth_ptp_backup];#divide 1
#set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_clk_qspi_backup] + ${timing_margin} + $period_uncertainty1] 		[get_clocks clk_qspi_backup];#divide 1
#set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_gtim_clk_backup] + ${timing_margin} + $period_uncertainty2] -from [get_clocks gtim_clk_backup] -to [get_clocks gtim_clk_backup];#divide 2
#set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_clk_backup] + ${timing_margin} + $period_uncertainty1] -from [get_clocks clk_backup] -to [get_clocks gtim_clk_backup];#divide 1
#set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_gtim_clk_backup] + ${timing_margin} + $period_uncertainty1] -from [get_clocks gtim_clk_backup] -to [get_clocks clk_backup];#divide 1
#set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_clk_backup] + ${timing_margin} + $period_uncertainty1] -from [get_clocks clk_backup_4div_aon] -to [get_clocks clk_backup];#divide 1
#set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_clk_backup] + ${timing_margin} + $period_uncertainty1] [get_clocks psi5_4m_clk_backup];#divide 1
remove_clock_uncertainty [get_clocks clk_backup_4div_aon] -setup 
set period_uncertainty [expr (${105M_period}/2 -${35M_period})]
set_clock_uncertainty -setup [expr $setup_margin + ${cts_skew} + [set jitter_clk_backup_4div_aon] + ${timing_margin} + $period_uncertainty] [get_clocks clk_backup_4div_aon]
## only for top;after insert_DFT,need re-source the file
if {$RTL_DFT} {
	source -e -v [which after_scan_func.tcl]		
}

