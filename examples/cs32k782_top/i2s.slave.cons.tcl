#-----------------------------------------------------------------------
set i2s0_s_sd_outputs   "P02_02 P00_02"
set i2s0_s_sd_inputs    "P02_02 P00_02"
set i2s0_s_sck_inputs   "P02_00 P00_00"
set i2s0_s_ws_inputs  	"P02_03 P00_03"
set i2s0_s_sclki        "i2s0_slave_clk00 i2s0_slave_clk01"

#-----------------------------------------------------------------------
set i2s1_s_sd_outputs   "P14_04 P11_06"
set i2s1_s_sd_inputs    "P14_04 P11_06"
set i2s1_s_sck_inputs   "P14_06 P11_02"
set i2s1_s_ws_inputs  	"P14_03 P11_09"
set i2s1_s_sclki  		"i2s1_slave_clk00 i2s1_slave_clk01"

#-----------------------------------------------------------------------
set i2s2_s_sd_outputs   "P20_08 P22_02"
set i2s2_s_sd_inputs    "P20_08 P22_02"
set i2s2_s_sck_inputs   "P20_06 P22_00"
set i2s2_s_ws_inputs  	"P20_09 P22_03"
set i2s2_s_sclki  		"i2s2_slave_clk00 i2s2_slave_clk01"

#-----------------------------------------------------------------------
set i2s3_s_sd_outputs   "P33_04"
set i2s3_s_sd_inputs    "P33_04"
set i2s3_s_sck_inputs   "P33_02"
set i2s3_s_ws_inputs  	"P33_05"
set i2s3_s_sclki  		"i2s3_slave_clk00"

#-----------------------------------------------------------------------
## delete slow pad
proc pad_slow_delete {padlist}  {

    foreach {pad_name} $padlist {
        set pad_ref [get_attribute [get_cells u_io_ring/u_${pad_name}] ref_name]
    
        if { [regexp "SLOW" $pad_ref] } {
            set index [lsearch -exact $padlist $pad_name]
            if { $index != -1} {
                set padlist [lreplace $padlist $index $index]
            }
        } 
    }
    return $padlist
}


#####------------Fast GPIO------
#set i2s_period          ${6p25M_period}
set tsu_WS_S_min        2
set th_WS_S_min         3
set tsu_SD_SR_min       3   
set th_SD_SR_min        3
set tv_SD_ST_max        15
set th_SD_ST_min        4


if {$OPT_STAGE=="post_sta"} {
if {$IO_OUT_DRIVE == "STRONG_MEDIUM" || $IO_OUT_DRIVE == "STRONG_SHARP"} {
	set i2s0_s_sd_outputs            [pad_slow_delete $i2s0_s_sd_outputs        ]
    set i2s0_s_sd_inputs             [pad_slow_delete $i2s0_s_sd_inputs         ]
    set i2s0_s_sck_inputs            [pad_slow_delete $i2s0_s_sck_inputs        ]
	set i2s0_s_ws_inputs             [pad_slow_delete $i2s0_s_ws_inputs         ]
	set i2s1_s_sd_outputs            [pad_slow_delete $i2s1_s_sd_outputs        ]
    set i2s1_s_sd_inputs             [pad_slow_delete $i2s1_s_sd_inputs         ]
    set i2s1_s_sck_inputs            [pad_slow_delete $i2s1_s_sck_inputs        ]
	set i2s1_s_ws_inputs             [pad_slow_delete $i2s1_s_ws_inputs         ]
	set i2s2_s_sd_outputs            [pad_slow_delete $i2s2_s_sd_outputs        ]
    set i2s2_s_sd_inputs             [pad_slow_delete $i2s2_s_sd_inputs         ]
    set i2s2_s_sck_inputs            [pad_slow_delete $i2s2_s_sck_inputs        ]
	set i2s2_s_ws_inputs             [pad_slow_delete $i2s2_s_ws_inputs         ]
	set i2s3_s_sd_outputs            [pad_slow_delete $i2s3_s_sd_outputs        ]
    set i2s3_s_sd_inputs             [pad_slow_delete $i2s3_s_sd_inputs         ]
    set i2s3_s_sck_inputs            [pad_slow_delete $i2s3_s_sck_inputs        ]
	set i2s3_s_ws_inputs             [pad_slow_delete $i2s3_s_ws_inputs         ]
}
}

##slave mode---------------------------------------------------------------------
# WS input
set input_ws_setup          $tsu_WS_S_min
set input_ws_hold           [expr $i2s_period * 0.5 + $th_WS_S_min]
set input_delay_ws_min      [expr $input_ws_hold]             
set input_delay_ws_max      [expr $i2s_period - $input_ws_setup]

# SD receive
set input_sd_setup_time_s   $tsu_SD_SR_min
set input_sd_hold_time_s    $th_SD_SR_min 
set input_delay_sd_s_min    [expr $input_sd_hold_time_s] 
set input_delay_sd_s_max    [expr $i2s_period - $input_sd_setup_time_s]

# SD transmit
set output_sd_hold_time_s   $th_SD_ST_min         
set output_sd_setup_time_s  [expr $i2s_period - $tv_SD_ST_max]
set output_delay_sd_s_min   [expr 0 - $output_sd_hold_time_s] 
set output_delay_sd_s_max   [expr $output_sd_setup_time_s]


########################## slave input/output delay #############################

set i2s_slv_io_cnst_list "
set_input_delay   input_delay_sd_s_    i2s0_slave_clk0  i2s0_s_sd_inputs   
set_output_delay  output_delay_sd_s_   i2s0_slave_clk0  i2s0_s_sd_outputs  
set_input_delay   input_delay_ws_      i2s0_slave_clk0  i2s0_s_ws_inputs  
set_input_delay   input_delay_sd_s_    i2s0_slave_clk1  i2s0_s_sd_inputs   
set_output_delay  output_delay_sd_s_   i2s0_slave_clk1  i2s0_s_sd_outputs  
set_input_delay   input_delay_ws_      i2s0_slave_clk1  i2s0_s_ws_inputs   
set_input_delay   input_delay_sd_s_    i2s1_slave_clk0  i2s1_s_sd_inputs 
set_output_delay  output_delay_sd_s_   i2s1_slave_clk0  i2s1_s_sd_outputs  
set_input_delay   input_delay_ws_      i2s1_slave_clk0  i2s1_s_ws_inputs     
set_input_delay   input_delay_sd_s_    i2s1_slave_clk1  i2s1_s_sd_inputs   
set_output_delay  output_delay_sd_s_   i2s1_slave_clk1  i2s1_s_sd_outputs  
set_input_delay   input_delay_ws_      i2s1_slave_clk1  i2s1_s_ws_inputs     
set_input_delay   input_delay_sd_s_    i2s2_slave_clk0  i2s2_s_sd_inputs   
set_output_delay  output_delay_sd_s_   i2s2_slave_clk0  i2s2_s_sd_outputs   
set_input_delay   input_delay_ws_      i2s2_slave_clk0  i2s2_s_ws_inputs     
set_input_delay   input_delay_sd_s_    i2s2_slave_clk1  i2s2_s_sd_inputs   
set_output_delay  output_delay_sd_s_   i2s2_slave_clk1  i2s2_s_sd_outputs   
set_input_delay   input_delay_ws_      i2s2_slave_clk1  i2s2_s_ws_inputs     
set_input_delay   input_delay_sd_s_    i2s3_slave_clk0  i2s3_s_sd_inputs   
set_output_delay  output_delay_sd_s_   i2s3_slave_clk0  i2s3_s_sd_outputs   
set_input_delay   input_delay_ws_      i2s3_slave_clk0  i2s3_s_ws_inputs     
"
foreach {command dlyval padclk spadlist} $i2s_slv_io_cnst_list {
    puts "cmd=$command, dlymin=[subst $${dlyval}min], dlymax=[subst $${dlyval}max], clk=$padclk, pad=[subst $$spadlist], $spadlist"
    set dlyval_min [subst $${dlyval}min]
    set dlyval_max [subst $${dlyval}max]
    set implpadlist [subst $$spadlist]
    if { $implpadlist != ""} {
        foreach {single_pad} $implpadlist {
            if {[regexp "SLOW" [get_attribute [get_cells u_io_ring/u_${single_pad}] ref_name] ] } {
                set patch_val_slow 0
                puts "slave slow pad found, $single_pad"
            } else {
                set patch_val_slow 0
            }
            if {[string match "*output*" $commond]} {
                puts "i2s_slv_io_impl dbg: $command -min [expr $dlyval_min + $patch_val_slow] -clock_fall $padclk \[get_ports $single_pad] -add_delay"
                puts "i2s_slv_io_impl dbg: $command -max [expr $dlyval_max - $patch_val_slow] -clock_fall $padclk \[get_ports $single_pad] -add_delay"
                eval $command -min [expr $dlyval_min + $patch_val_slow] -clock_fall $padclk [get_ports $single_pad] -add_delay 
                eval $command -max [expr $dlyval_max - $patch_val_slow] -clock_fall $padclk [get_ports $single_pad] -add_delay   
            } else {
                puts "i2s_slv_io_impl dbg: $command -min [expr $dlyval_min + $patch_val_slow] -clock $padclk \[get_ports $single_pad] -add_delay"
                puts "i2s_slv_io_impl dbg: $command -max [expr $dlyval_max - $patch_val_slow] -clock $padclk \[get_ports $single_pad] -add_delay"
                eval $command -min [expr $dlyval_min + $patch_val_slow] -clock $padclk [get_ports $single_pad] -add_delay 
                eval $command -max [expr $dlyval_max - $patch_val_slow] -clock $padclk [get_ports $single_pad] -add_delay 
            }
        }
    } else {
        puts "$spadlist is null, no io delay constrain"
    }
}

