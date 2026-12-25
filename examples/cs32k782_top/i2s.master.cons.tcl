#-----------------------------------------------------------------------
set i2s0_m_mck_outputs  "P02_01 P00_01"
set i2s0_m_sd_outputs   "P02_02 P00_02"
set i2s0_m_sd_inputs    "P02_02 P00_02"
set i2s0_m_sck_outputs  "P02_00 P00_00"
set i2s0_m_ws_outputs  	"P02_03 P00_03"
set i2s0_m_sclko        "i2s0_master_clk00_pll1 i2s0_master_clk01_pll1 \
						 i2s0_master_clk00_pll2 i2s0_master_clk01_pll2"

#-----------------------------------------------------------------------
set i2s1_m_mck_outputs  "P14_05 P11_03"
set i2s1_m_sd_outputs   "P14_04 P11_06"
set i2s1_m_sd_inputs    "P14_04 P11_06"
set i2s1_m_sck_outputs  "P14_06 P11_02"
set i2s1_m_ws_outputs  	"P14_03 P11_09"
set i2s1_m_sclko  		"i2s1_master_clk00_pll1 i2s1_master_clk01_pll1 \
						 i2s1_master_clk00_pll2 i2s1_master_clk01_pll2"						 

#-----------------------------------------------------------------------
set i2s2_m_mck_outputs  "P20_07 P22_01"
set i2s2_m_sd_outputs   "P20_08 P22_02"
set i2s2_m_sd_inputs    "P20_08 P22_02"
set i2s2_m_sck_outputs  "P20_06 P22_00"
set i2s2_m_ws_outputs  	"P20_09 P22_03"
set i2s2_m_sclko  		"i2s2_master_clk00_pll1 i2s2_master_clk01_pll1 \
						 i2s2_master_clk00_pll2 i2s2_master_clk01_pll2"

#-----------------------------------------------------------------------
set i2s3_m_mck_outputs  "P33_03"
set i2s3_m_sd_outputs   "P33_04"
set i2s3_m_sd_inputs    "P33_04"
set i2s3_m_sck_outputs  "P33_02"
set i2s3_m_ws_outputs  	"P33_05"
set i2s3_m_sclko  		"i2s3_master_clk00_pll1 \
						 i2s3_master_clk00_pll2"	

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
set i2s_period          ${6.25M_period}
set tv_WS_M_max          4
set th_WS_M_min         -3
set tsu_SD_MR_min       2   
set th_SD_MR_min        4
set tv_SD_MT_max        4
set th_SD_MT_min        -2


if {$OPT_STAGE=="post_sta"} {
if {$IO_OUT_DRIVE == "STRONG_MEDIUM" || $IO_OUT_DRIVE == "STRONG_SHARP"} {
	set i2s0_m_mck_outputs           [pad_slow_delete $i2s0_m_mck_outputs        ]
	set i2s0_m_sd_outputs            [pad_slow_delete $i2s0_m_sd_outputs         ]
    set i2s0_m_sd_inputs             [pad_slow_delete $i2s0_m_sd_inputs          ]
    set i2s0_m_sck_outputs           [pad_slow_delete $i2s0_m_sck_outputs        ]
	set i2s0_m_ws_outputs            [pad_slow_delete $i2s0_m_ws_outputs         ]
    set i2s1_m_mck_outputs           [pad_slow_delete $i2s1_m_mck_outputs        ]
	set i2s1_m_sd_outputs            [pad_slow_delete $i2s1_m_sd_outputs         ]
    set i2s1_m_sd_inputs             [pad_slow_delete $i2s1_m_sd_inputs          ]
    set i2s1_m_sck_outputs           [pad_slow_delete $i2s1_m_sck_outputs        ]
	set i2s1_m_ws_outputs            [pad_slow_delete $i2s1_m_ws_outputs         ]
    set i2s2_m_mck_outputs           [pad_slow_delete $i2s2_m_mck_outputs        ]
	set i2s2_m_sd_outputs            [pad_slow_delete $i2s2_m_sd_outputs         ]
    set i2s2_m_sd_inputs             [pad_slow_delete $i2s2_m_sd_inputs          ]
    set i2s2_m_sck_outputs           [pad_slow_delete $i2s2_m_sck_outputs        ]
	set i2s2_m_ws_outputs            [pad_slow_delete $i2s2_m_ws_outputs         ]
    set i2s3_m_mck_outputs           [pad_slow_delete $i2s3_m_mck_outputs        ]
	set i2s3_m_sd_outputs            [pad_slow_delete $i2s3_m_sd_outputs         ]
    set i2s3_m_sd_inputs             [pad_slow_delete $i2s3_m_sd_inputs          ]
    set i2s3_m_sck_outputs           [pad_slow_delete $i2s3_m_sck_outputs        ]
	set i2s3_m_ws_outputs            [pad_slow_delete $i2s3_m_ws_outputs         ]
}
}

##master mode---------------------------------------------------------------------
# WS output
set output_ws_setup          [expr $i2s_period - $tv_WS_M_max]
set output_ws_hold           $th_WS_M_min
set output_delay_ws_min      [expr 0 - $output_ws_hold]             
set output_delay_ws_max      $output_ws_setup

# SD transmit
set output_sd_setup_time_m   [expr $i2s_period - $tv_SD_MT_max]
set output_sd_hold_time_m    $th_SD_MT_min
set output_delay_sd_m_min    [expr 0 - $output_sd_hold_time_m] 
set output_delay_sd_m_max    [expr $output_sd_setup_time_m]

# SD receive
set input_sd_hold_time_m     $th_SD_MR_min       
set input_sd_setup_time_m    $tsu_SD_MR_min
set input_delay_sd_m_min     [expr $input_sd_hold_time_m] 
set input_delay_sd_m_max     [expr $i2s_period - $input_sd_setup_time_m]


##########################master input delay##############################
foreach src "pll1 pll2" {
    set i2s_mst_in_list "
	sd   		i2s0_master_clk00_$src       \$i2s0_m_sd_inputs         
	sd   		i2s0_master_clk01_$src       \$i2s0_m_sd_inputs         
	sd   		i2s1_master_clk00_$src       \$i2s1_m_sd_inputs         
	sd   		i2s1_master_clk01_$src       \$i2s1_m_sd_inputs         
	sd   		i2s2_master_clk00_$src       \$i2s2_m_sd_inputs         
	sd   		i2s2_master_clk01_$src       \$i2s2_m_sd_inputs         
	sd  		i2s3_master_clk00_$src       \$i2s3_m_sd_inputs   
	"
	foreach {type in_clk in_pad} $i2s_mst_in_list {
		echo "$type $in_clk $in_pad"
		if {[subst $in_pad]!=""} {
		set_input_delay [set input_delay_${type}_m_max] -clock $in_clk -max [get_ports [subst $in_pad]]
		set_input_delay [set input_delay_${type}_m_min] -clock $in_clk -min [get_ports [subst $in_pad]]
		}
	}

	set i2s_mst_out_list "
	sd   		i2s0_master_clk00_$src       \$i2s0_m_sd_outputs         
	sd   		i2s0_master_clk01_$src       \$i2s0_m_sd_outputs         
	sd   		i2s1_master_clk00_$src       \$i2s1_m_sd_outputs         
	sd   		i2s1_master_clk01_$src       \$i2s1_m_sd_outputs         
	sd   		i2s2_master_clk00_$src       \$i2s2_m_sd_outputs         
	sd   		i2s2_master_clk01_$src       \$i2s2_m_sd_outputs         
	sd  		i2s3_master_clk00_$src       \$i2s3_m_sd_outputs   
    ws   		i2s0_master_clk00_$src       \$i2s0_m_ws_outputs         
	ws   		i2s0_master_clk01_$src       \$i2s0_m_ws_outputs         
	ws   		i2s1_master_clk00_$src       \$i2s1_m_ws_outputs         
	ws   		i2s1_master_clk01_$src       \$i2s1_m_ws_outputs         
	ws   		i2s2_master_clk00_$src       \$i2s2_m_ws_outputs         
	ws   		i2s2_master_clk01_$src       \$i2s2_m_ws_outputs         
	ws  		i2s3_master_clk00_$src       \$i2s3_m_ws_outputs
	"
	foreach {type out_clk out_pad} $i2s_mst_out_list {
		if {[subst $out_pad]!=""} {
		set_output_delay [set output_delay_${type}_m_max] -clock_fall -clock $out_clk -max [get_ports [subst $out_pad]]
		set_output_delay [set output_delay_${type}_m_min] -clock_fall -clock $out_clk -min [get_ports [subst $out_pad]]
		}
	}

}

					 					 			 							 					
