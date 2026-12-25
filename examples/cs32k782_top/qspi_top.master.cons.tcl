#-----------------------------------------------------------------------
#set qspi0_mdata_inputs  "P20_12 P22_09 P22_06"
set qspi0_mdata_inputs  "P20_12"
#set qspi0_mdata_outputs "P22_05 P22_10 P20_12 P20_14"
set qspi0_mdata_outputs "P20_12 P20_14"
#set qspi0_mdata_slso    "P20_08 P20_09 P20_13 P11_11 P11_02 P20_10 P33_05 P20_06 P20_03 P22_11 P23_06 P11_10 P15_00"
set qspi0_mdata_slso    "P20_08 P20_09 P20_13 P11_10 P11_11 P11_02 P20_10 P33_05 P20_06 P20_03 P15_00"
#set qspi0_sclko  		"qspi0_master_clk00_pll1 qspi0_master_clk01_pll1 qspi0_master_clk03_pll1 qspi0_master_clk04_pll1 \
						 qspi0_master_clk00_pll2 qspi0_master_clk01_pll2 qspi0_master_clk03_pll2 qspi0_master_clk04_pll2"
set qspi0_sclko  		"qspi0_master_clk00_pll1 qspi0_master_clk01_pll1 \
						 qspi0_master_clk00_pll2 qspi0_master_clk01_pll2"

#-----------------------------------------------------------------------
set qspi1_mdata_inputs  "P10_01 P11_03 "
#set qspi1_mdata_outputs "P11_09 P10_01 P10_03 P10_04"
set qspi1_mdata_outputs "P11_09 P10_01 P10_03"
#set qspi1_mdata_slso    "P20_08 P20_09 P20_13 P11_10 P11_11 P11_02 P33_10 P33_05 P10_04 P10_05 P10_00"
set qspi1_mdata_slso    "P20_08 P20_09 P20_13 P11_10 P11_11 P11_02 P33_10 P33_05 P10_05"
set qspi1_sclko   		"qspi1_master_clk00_pll1 qspi1_master_clk01_pll1 \
						 qspi1_master_clk00_pll2 qspi1_master_clk01_pll2"						 

#-----------------------------------------------------------------------
#set qspi2_mdata_inputs          "P15_04 P15_07 P34_04 P15_02 "
set qspi2_mdata_inputs          "P15_04 P15_07 P21_03 P15_02"
#set qspi2_mdata_outputs         "P34_05 P15_05 P15_06"
set qspi2_mdata_outputs         "P15_05 P15_06 P13_03"
#set qspi2_mdata_lvds_inputsn    "P21_02 P14_09"
#set qspi2_mdata_lvds_inputsp    "P21_03 P14_10"
#set qspi2_mdata_lvds_outputsn   "P13_02"
#set qspi2_mdata_lvds_outputsp   "P13_03"
#set qspi2_mdata_slso            "P15_02 P14_02 P14_06 P14_03 P14_07 P15_01 P33_13 P20_10 P20_06 P20_03 P34_03 P33_02 P33_06 P33_15 P33_04 P32_06"
set qspi2_mdata_slso            "P15_02 P14_02 P14_06 P14_03 P15_01 P20_10 P20_06 P20_03 P33_02 P33_06 P33_04"
#set qspi2_sclko  				"qspi2_master_clk00_pll1 qspi2_master_clk01_pll1 qspi2_master_clk02_pll1 qspi2_master_clk03_pll1 \
								 qspi2_master_clk00_pll2 qspi2_master_clk01_pll2 qspi2_master_clk02_pll2 qspi2_master_clk03_pll2 \
								 qspi2_lvds_master_clk00_pll1 qspi2_lvds_master_clk01_pll1 \
								 qspi2_lvds_master_clk00_pll2 qspi2_lvds_master_clk01_pll2"	
set qspi2_sclko  				"qspi2_master_clk00_pll1 qspi2_master_clk01_pll1 qspi2_master_clk02_pll1 qspi2_master_clk03_pll1 \
								 qspi2_master_clk00_pll2 qspi2_master_clk01_pll2 qspi2_master_clk02_pll2 qspi2_master_clk03_pll2 \
								 qspi2_master_clk04_pll1\
								 qspi2_master_clk04_pll2"

#-----------------------------------------------------------------------
#set qspi3_mdata_inputs  "P02_05 P10_07 P01_05"
set qspi3_mdata_inputs  "P02_05 P22_01"
#set qspi3_mdata_outputs "P02_06 P01_06 P10_06"
set qspi3_mdata_outputs "P02_06 P10_06 P22_00"
#set qspi3_mdata_slso    "P02_04 P02_00 P02_01 P02_02 P00_05 P02_03 P00_02 P02_08 P00_08 P00_09 P10_05 P01_03 P01_04"
set qspi3_mdata_slso    "P02_04 P02_00 P02_01 P02_02 P00_05 P02_03 P00_02 P02_08 P00_08 P00_09 P10_05 P22_02"
#set qspi3_sclko  		"qspi3_master_clk00_pll1 qspi3_master_clk01_pll1 qspi3_master_clk02_pll1 \
						 qspi3_master_clk00_pll2 qspi3_master_clk01_pll2 qspi3_master_clk02_pll2"	
set qspi3_sclko  		"qspi3_master_clk00_pll1 qspi3_master_clk01_pll1 \
						 qspi3_master_clk00_pll2 qspi3_master_clk01_pll2"

#-----------------------------------------------------------------------
#set qspi4_mdata_inputs          "P33_13 P22_01"
#set qspi4_mdata_outputs         "P22_00 P33_12"
#set qspi4_mdata_lvds_inputsn    "P21_02 P21_00"
#set qspi4_mdata_lvds_inputsp    "P21_03 P21_01"
#set qspi4_mdata_lvds_outputsn   "P22_02"
#set qspi4_mdata_lvds_outputsp   "P22_03"
#set qspi4_mdata_slso            "P33_10 P33_09 P33_03 P33_08 P22_02 P23_05 P23_04 P02_01 P33_07 P23_01"
#set qspi4_sclko  				"qspi4_master_clk00_pll1 qspi4_master_clk01_pll1 \
								 qspi4_master_clk00_pll2 qspi4_master_clk01_pll2 \
								 qspi4_lvds_master_clk00_pll1 spi4_lvds_master_clk01_pll1 \
								 qspi4_lvds_master_clk00_pll2 spi4_lvds_master_clk01_pll2" 	

#-----------------------------------------------------------------------
#set qspi5_mdata_inputs  "P14_05"
#set qspi5_mdata_outputs "P14_06"
#set qspi5_mdata_slso    "P15_06"
#set qspi5_sclko  		"qspi5_master_clk00_pll1 \
						 qspi5_master_clk00_pll2"		

#-----------------------------------------------------------------------
#set qspi6_mdata_inputs  "P33_05"
#set qspi6_mdata_outputs "P33_06"
#set qspi6_mdata_slso    "P34_01 P33_03"
#set qspi6_sclko		    "qspi6_master_clk00_pll1 qspi6_master_clk02_pll1 \
						 qspi6_master_clk00_pll2 qspi6_master_clk02_pll2"

#----------------------------------------------------------------------
#set qspi7_mdata_inputs  "P11_13"
#set qspi7_mdata_outputs "P11_08"
#set qspi7_mdata_slso    "P11_14 P11_15"
#set qspi7_sclko  		"qspi7_master_clk00_pll1 \
						 qspi7_master_clk00_pll2"

#----------------------------------------------------------------------
#set qspi8_mdata_inputs  "P14_04 P23_03"
#set qspi8_mdata_outputs "P23_02 P14_01"
#set qspi8_mdata_slso    "P14_08 P23_06"
#set qspi8_sclko  		"qspi8_master_clk00_pll1 qspi8_master_clk01_pll1 \
						 qspi8_master_clk00_pll2 qspi8_master_clk01_pll2"

#----------------------------------------------------------------------
#set qspi9_mdata_inputs  "P11_00 P00_00"
#set qspi9_mdata_outputs "P11_01 P00_01"
#set qspi9_mdata_slso    "P02_11 P12_01"
#set qspi9_sclko  		"qspi9_master_clk00_pll1 qspi9_master_clk01_pll1 \
						 qspi9_master_clk00_pll2 qspi9_master_clk01_pll2"	
						 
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
						 

if {$IO_OUT_DRIVE == "STRONG_MEDIUM"} {    
    #####------------SM------
    set t51_min             -7
    set t51_max             7
    set qspi_period         ${20M_period}
    set clkskew             5
    set t52                 35
    set t53                 -5
    set t510_min            -7       
    set t510_max            7
} elseif {$IO_OUT_DRIVE == "MEDIUM"} {     
    #####-------------M------
    set t51_min             -20
    set t51_max             20
    set qspi_period         ${6.25M_period}
    set clkskew             10
    set t52                 80
    set t53                 -15
    set t510_min            -20           
    set t510_max            20
} else {
    #####------------SS------
    set t51_min_patch       0
    set t51_min             -4
    set t51_max             5
    set qspi_period         ${20M_period}
    set clkskew             2   
    set t52                 25 
    set t53                 -2
    set t510_min            -4      
    set t510_max            5
}
if {$OPT_STAGE=="post_sta"} {
if {$IO_OUT_DRIVE == "STRONG_MEDIUM" || $IO_OUT_DRIVE == "STRONG_SHARP"} {
	set qspi0_mdata_inputs           [pad_slow_delete $qspi0_mdata_inputs          ]
	set qspi0_mdata_outputs          [pad_slow_delete $qspi0_mdata_outputs         ]
	set qspi0_mdata_slso             [pad_slow_delete $qspi0_mdata_slso            ]
	set qspi1_mdata_inputs           [pad_slow_delete $qspi1_mdata_inputs          ]
	set qspi1_mdata_outputs          [pad_slow_delete $qspi1_mdata_outputs         ]
	set qspi1_mdata_slso             [pad_slow_delete $qspi1_mdata_slso            ]
	set qspi2_mdata_inputs           [pad_slow_delete $qspi2_mdata_inputs          ]
	set qspi2_mdata_outputs          [pad_slow_delete $qspi2_mdata_outputs         ]
	#set qspi2_mdata_lvds_inputsn     [pad_slow_delete $qspi2_mdata_lvds_inputsn    ]
	#set qspi2_mdata_lvds_inputsp     [pad_slow_delete $qspi2_mdata_lvds_inputsp    ]
	#set qspi2_mdata_lvds_outputsn    [pad_slow_delete $qspi2_mdata_lvds_outputsn   ]
	#set qspi2_mdata_lvds_outputsp    [pad_slow_delete $qspi2_mdata_lvds_outputsp   ]
	set qspi2_mdata_slso             [pad_slow_delete $qspi2_mdata_slso            ]
	set qspi3_mdata_inputs           [pad_slow_delete $qspi3_mdata_inputs          ]
	set qspi3_mdata_outputs          [pad_slow_delete $qspi3_mdata_outputs         ]
	set qspi3_mdata_slso             [pad_slow_delete $qspi3_mdata_slso            ]
	#set qspi4_mdata_inputs           [pad_slow_delete $qspi4_mdata_inputs          ]
	#set qspi4_mdata_outputs          [pad_slow_delete $qspi4_mdata_outputs         ]
	#set qspi4_mdata_lvds_inputsn     [pad_slow_delete $qspi4_mdata_lvds_inputsn    ]
	#set qspi4_mdata_lvds_inputsp     [pad_slow_delete $qspi4_mdata_lvds_inputsp    ]
	#set qspi4_mdata_lvds_outputsn    [pad_slow_delete $qspi4_mdata_lvds_outputsn   ]
	#set qspi4_mdata_lvds_outputsp    [pad_slow_delete $qspi4_mdata_lvds_outputsp   ]
	#set qspi4_mdata_slso             [pad_slow_delete $qspi4_mdata_slso            ]
	#set qspi5_mdata_inputs           [pad_slow_delete $qspi5_mdata_inputs          ]
	#set qspi5_mdata_outputs          [pad_slow_delete $qspi5_mdata_outputs         ]
	#set qspi5_mdata_slso             [pad_slow_delete $qspi5_mdata_slso            ]
	#set qspi6_mdata_inputs           [pad_slow_delete $qspi6_mdata_inputs          ]
	#set qspi6_mdata_outputs          [pad_slow_delete $qspi6_mdata_outputs         ]
	#set qspi6_mdata_slso             [pad_slow_delete $qspi6_mdata_slso            ]
	#set qspi7_mdata_inputs           [pad_slow_delete $qspi7_mdata_inputs          ]
	#set qspi7_mdata_outputs          [pad_slow_delete $qspi7_mdata_outputs         ]
	#set qspi7_mdata_slso             [pad_slow_delete $qspi7_mdata_slso            ]
	#set qspi8_mdata_inputs           [pad_slow_delete $qspi8_mdata_inputs          ]
	#set qspi8_mdata_outputs          [pad_slow_delete $qspi8_mdata_outputs         ]
	#set qspi8_mdata_slso             [pad_slow_delete $qspi8_mdata_slso            ]
	#set qspi9_mdata_inputs           [pad_slow_delete $qspi9_mdata_inputs          ]
	#set qspi9_mdata_outputs          [pad_slow_delete $qspi9_mdata_outputs         ]
	#set qspi9_mdata_slso             [pad_slow_delete $qspi9_mdata_slso            ]	
}
}

set output_setup_time   [expr $qspi_period - $t51_max]
set output_hold_time    $t51_min          

set output_slso_setup   [expr $qspi_period - $t510_max]
set output_slso_hold    $t510_min

set output_delay_slso_min     [expr 0 - $output_slso_hold]             
set output_delay_slso_max      $output_slso_setup

set input_hold_time     $t53          
set input_setup_time    $t52


#set tx_data_lvds_max    4.682
#set tx_clk_lvds_max    4.682

#set tx_data_lvds_min    1.974 
#set tx_clk_lvds_min    1.974 
#####-----------LVDS--lvds2pad rx-----
#set rxp_data_lvds_max    1.874
#set rxm_data_lvds_max    2.167 

#set rxp_data_lvds_min    1.227 
#set rxm_data_lvds_min    1.355 
#####-----------LVDS--QSPI2-----
#set lvds2_qspi_period       ${20M_period}
#set lvds2_clkskew           1

#set t51_lvds_min   			-4
#set t51_lvds_max   			5
#set t52_lvds_qspi2 			25
#set t53_lvds_qspi2 			-2

#set lvds2_output_hold_time    $t51_lvds_min          
#set lvds2_output_setup_time   [expr $lvds2_qspi_period - $t51_lvds_max]

#set lvds2_input_setup_time  $t52_lvds_qspi2
#set lvds2_input_hold_time   $t53_lvds_qspi2

#####-----------LVDS--QSPI4-----
#set lvds4_qspi_period        ${20M_period}
#set lvds4_clkskew            1
#set t52_lvds_qspi4           25
#set t53_lvds_qspi4           -2

#set lvds4_output_setup_time   [expr $lvds4_qspi_period - $t51_lvds_max]
#set lvds4_output_hold_time    $t51_lvds_min

#set lvds4_input_setup_time  $t52_lvds_qspi4
#set lvds4_input_hold_time   $t53_lvds_qspi4

#if {$IO_OUT_DRIVE == "STRONG_MEDIUM"} {
    #####------------SM------
#    set  t510_lvds_min    -10         
#    set  t510_lvds_max     10       
#} elseif {$IO_OUT_DRIVE == "MEDIUM"} {
    #####------------M------
#    set  t510_lvds_min   -30         
#    set  t510_lvds_max    30    
#} else {
    #####------------SS------
#    set  t510_lvds_min    -4
#    set  t510_lvds_max    5.5       
#}

#set output_lvds_slso_setup   [expr $lvds4_qspi_period - $t510_lvds_max]
#set output_lvds_slso_hold    $t510_lvds_min

#set output_delay_lvds_slso_min     [expr 0 - $output_lvds_slso_hold  - $tx_clk_lvds_max]             
#set output_delay_lvds_slso_max     [expr     $output_lvds_slso_setup - $tx_clk_lvds_min]

##master mode--------------------------------------------------------------------------------------------------------
set input_delay_data_min     [expr $input_hold_time] 
set input_delay_data_max     [expr $qspi_period - $input_setup_time]
set output_delay_data_min    [expr - $output_hold_time] 
set output_delay_data_max    [expr $output_setup_time]

#set input_lvds2_delay_min     [expr $lvds2_input_hold_time] 
#set input_lvds2_delay_max     [expr $lvds2_qspi_period - $lvds2_input_setup_time]
#set input_delay_lvds2p_min     [expr $lvds2_input_hold_time + $rxp_data_lvds_min - $rxp_data_lvds_max] 
#set input_delay_lvds2p_max     [expr $lvds2_qspi_period - $lvds2_input_setup_time + $rxp_data_lvds_max - $rxp_data_lvds_min]
#set input_delay_lvds2n_min     [expr $lvds2_input_hold_time + $rxm_data_lvds_min - $rxm_data_lvds_max] 
#set input_delay_lvds2n_max     [expr $lvds2_qspi_period - $lvds2_input_setup_time + $rxm_data_lvds_max - $rxm_data_lvds_min]

#set output_delay_lvds2_data_min    [expr - $lvds2_output_hold_time + $tx_data_lvds_min - $tx_clk_lvds_max] 
#set output_delay_lvds2_data_max    [expr $lvds2_output_setup_time + $tx_data_lvds_max - $tx_clk_lvds_min]

#set input_lvds4_delay_min     [expr $lvds4_input_hold_time] 
#set input_lvds4_delay_max     [expr $lvds4_qspi_period - $lvds4_input_setup_time]
#set input_delay_lvds4p_min     [expr $lvds4_input_hold_time + $rxp_data_lvds_min - $rxp_data_lvds_max] 
#set input_delay_lvds4p_max     [expr $lvds4_qspi_period - $lvds4_input_setup_time + $rxp_data_lvds_max - $rxp_data_lvds_min]
#set input_delay_lvds4n_min     [expr $lvds4_input_hold_time + $rxm_data_lvds_min - $rxm_data_lvds_max] 
#set input_delay_lvds4n_max     [expr $lvds4_qspi_period - $lvds4_input_setup_time + $rxm_data_lvds_max - $rxm_data_lvds_min]

#set output_delay_lvds4_data_min    [expr - $lvds4_output_hold_time + $tx_data_lvds_min - $tx_clk_lvds_max] 
#set output_delay_lvds4_data_max    [expr $lvds4_output_setup_time + $tx_data_lvds_max - $tx_clk_lvds_min]

##########################master input delay##############################
foreach src "pll1 pll2" {
	set qspi_mst_in_list "
	data   qspi0_master_clk00_$src       \$qspi0_mdata_inputs         
	data   qspi0_master_clk01_$src       \$qspi0_mdata_inputs         
	data   qspi1_master_clk00_$src       \$qspi1_mdata_inputs         
	data   qspi1_master_clk01_$src       \$qspi1_mdata_inputs         
	data   qspi2_master_clk00_$src       \$qspi2_mdata_inputs         
	data   qspi2_master_clk01_$src       \$qspi2_mdata_inputs         
	data   qspi2_master_clk02_$src       \$qspi2_mdata_inputs         
	data   qspi2_master_clk03_$src       \$qspi2_mdata_inputs 	
    data   qspi2_master_clk04_$src       \$qspi2_mdata_inputs        
	data   qspi3_master_clk00_$src       \$qspi3_mdata_inputs         
	data   qspi3_master_clk01_$src       \$qspi3_mdata_inputs         
	"
	foreach {type in_clk in_pad} $qspi_mst_in_list {
		echo "$type $in_clk $in_pad"
		if {[subst $in_pad]!=""} {
		set_input_delay [set input_delay_${type}_max] -clock $in_clk -max [get_ports [subst $in_pad]]
		set_input_delay [set input_delay_${type}_min] -clock $in_clk -min [get_ports [subst $in_pad]]
		}
	}
	set qspi_mst_out_list "
	data   		qspi0_master_clk00_$src       \$qspi0_mdata_outputs         
	data   		qspi0_master_clk01_$src       \$qspi0_mdata_outputs         
	data   		qspi1_master_clk00_$src       \$qspi1_mdata_outputs         
	data   		qspi1_master_clk01_$src       \$qspi1_mdata_outputs         
	data   		qspi2_master_clk00_$src       \$qspi2_mdata_outputs         
	data   		qspi2_master_clk01_$src       \$qspi2_mdata_outputs         
	data   		qspi2_master_clk02_$src       \$qspi2_mdata_outputs         
	data   		qspi2_master_clk03_$src       \$qspi2_mdata_outputs    
    data   		qspi2_master_clk04_$src       \$qspi2_mdata_outputs     
	data  		qspi3_master_clk00_$src       \$qspi3_mdata_outputs         
	data  	 	qspi3_master_clk01_$src       \$qspi3_mdata_outputs         
	slso   		qspi0_master_clk00_$src       \$qspi0_mdata_slso         
	slso   		qspi0_master_clk01_$src       \$qspi0_mdata_slso         
	slso   		qspi1_master_clk00_$src       \$qspi1_mdata_slso         
	slso   		qspi1_master_clk01_$src       \$qspi1_mdata_slso         
	slso   		qspi2_master_clk00_$src       \$qspi2_mdata_slso         
	slso   		qspi2_master_clk01_$src       \$qspi2_mdata_slso         
	slso   		qspi2_master_clk02_$src       \$qspi2_mdata_slso         
	slso   		qspi2_master_clk03_$src       \$qspi2_mdata_slso  
    slso   		qspi2_master_clk04_$src       \$qspi2_mdata_slso       
	slso   		qspi3_master_clk00_$src       \$qspi3_mdata_slso         
	slso   		qspi3_master_clk01_$src       \$qspi3_mdata_slso         
	"
	foreach {type out_clk out_pad} $qspi_mst_out_list {
		if {[subst $out_pad]!=""} {
		set_output_delay [set output_delay_${type}_max] -clock $out_clk -max [get_ports [subst $out_pad]]
		set_output_delay [set output_delay_${type}_min] -clock $out_clk -min [get_ports [subst $out_pad]]
		}
	}

}

					 					 			 							 					
