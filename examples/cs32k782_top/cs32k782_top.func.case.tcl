
if {$RTL_DFT} {


 } else {
if {[get_pins u_dftctrl/u_tcu_top/u_testmode_ctrl/mbist_mode_reg/Q -quiet] != ""} {;#{	#scanmode}
       set_case_analysis 0 [get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/mbist_mode_reg/Q]	
} elseif {[get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/mbist_mode_reg/QN -quiet] != ""} {	
       set_case_analysis 1 [get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/mbist_mode_reg/QN]	
}	
	
if {[get_pins u_dftctrl/u_tcu_top/u_testmode_ctrl/bscan_mode_reg/Q -quiet] != ""} {	
      set_case_analysis 0 [get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/bscan_mode_reg/Q]	
} elseif {[get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/bscan_mode_reg/QN -quiet] != ""} {	
      set_case_analysis 1 [get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/bscan_mode_reg/QN]	
}	
	
if {[get_pins u_dftctrl/u_tcu_top/u_testmode_ctrl/scanmode_reg/Q -quiet] != ""} {	
     set_case_analysis 0 [get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/scanmode_reg/Q]	
} elseif {[get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/scanmode_reg/QN -quiet] != ""} {	
     set_case_analysis 1 [get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/scanmode_reg/QN]	
}	





set_case_analysis 0 [get_pins u_dftctrl/pwron_mbist_perhss]
set_case_analysis 0 [get_pins u_dftctrl/pwron_mbist_cpuss]
set_case_analysis 0 [get_pins u_dftctrl/pwron_mbist]
set_case_analysis 0 [get_pins u_dftctrl/online_mbist]

set_case_analysis 0 [get_pins u_dftctrl/pwron_lbist_perhss]
set_case_analysis 0 [get_pins u_dftctrl/pwron_lbist_cpuss]
set_case_analysis 0 [get_pins u_dftctrl/pwron_lbist]

set_case_analysis 0 [get_pins u_dftctrl/online_lbist_perhss]
set_case_analysis 0 [get_pins u_dftctrl/online_lbist_cpuss]
set_case_analysis 0 [get_pins u_dftctrl/online_lbist]
}


set_case_analysis 0 [get_pins u_iomux/u_IDLE_BUF_SCANEN/u_IDEL_Buf/Y]		;#SCAN shift enable, high active

set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*DREAD0*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*DREAD1*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*TMEN*"]
set_case_analysis 1 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*LCK_CFG*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*PREPG*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*RECALL*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*VREAD*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*PROG*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*PROG2*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*ERASE*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*CONFEN*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*DPD*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*CHIP*"]
set_case_analysis 1 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*PORb*"]
set_case_analysis 1 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*SUPPLYON*"]
set_case_analysis 0 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*CEb*"]
set_case_analysis 1 [get_pins -leaf -of [filter [get_cells * -hiera] "full_name=~*GF40lpesf3h*"] -filter "full_name=~*WEb*"]


##sram setting 
### EMAS 0
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *sram*mw* && is_hierarchical == false"] -filter "full_name =~ */EMAS" -quiet] {	
	set_case_analysis 0 [get_pins $aa]
}	

### EMAW[0] 0	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *sram*mw* && is_hierarchical == false"] -filter "full_name =~ */EMAW[0]" -quiet] {	
	set_case_analysis 0 [get_pins $aa]
}	
	
### EMAW[1] 0	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *sram*mw* && is_hierarchical == false"] -filter "full_name =~ */EMAW[1]" -quiet] {	
	set_case_analysis 0 [get_pins $aa]
}	
	
### EMA[0] 0	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *sram*mw* && is_hierarchical == false"] -filter "full_name =~ */EMA[0]" -quiet] {	
	set_case_analysis 0 [get_pins $aa]
}	
	
### EMA[1] 1	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *sram*mw* && is_hierarchical == false"] -filter "full_name =~ */EMA[1]" -quiet] {	
	set_case_analysis 1 [get_pins $aa]
}	
	
### EMA[2] 0	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *sram*mw* && is_hierarchical == false"] -filter "full_name =~ */EMA[2]" -quiet] {	
	set_case_analysis 0 [get_pins $aa]
}	
	
##temp	
### RET1N 1 	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *sram*mw* && is_hierarchical == false"] -filter "full_name =~ */RET1N" -quiet] {	
	set_case_analysis 1 [get_pins $aa]
}	
	
##rom setting	
### EMA[0] 0	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *rom*mw* && is_hierarchical == false"] -filter "full_name =~ */EMA[0]"] {	
	set_case_analysis 0 [get_pins $aa]
}	
	
### EMA[1] 1	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *rom*mw* && is_hierarchical == false"] -filter "full_name =~ */EMA[1]"] {	
	set_case_analysis 1 [get_pins $aa]
}	
	
### EMA[2] 0	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *rom*mw* && is_hierarchical == false"] -filter "full_name =~ */EMA[2]"] {	
	set_case_analysis 0 [get_pins $aa]
}	
	
### KEN 1	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *rom*mw* && is_hierarchical == false"] -filter "full_name =~ */KEN"] {	
	set_case_analysis 1 [get_pins $aa]
}	
	
### PGEN 0	
foreach_in_collection aa [get_pins -of [get_cells * -hier -filter "full_name =~ *rom*mw* && is_hierarchical == false"] -filter "full_name =~ */PGEN"] {	
	set_case_analysis 0 [get_pins $aa]
}	


### Flashbist mode		#FlashBIST mode signal
if {[get_pins u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_pwr/fbist_pinmux_reg/Q -quiet] != ""} {		
	set_case_analysis 0 [get_pins  u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_pwr/fbist_pinmux_reg/Q]	
} elseif {[get_pins  u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_pwr/fbist_pinmux_reg/QN -quiet] != ""} {		
	set_case_analysis 1 [get_pins  u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_pwr/fbist_pinmux_reg/QN]	
}		
if {[get_pins u_dftctrl/u_tcu_top/u_testmode_ctrl/fbist_mode_reg/Q -quiet] != ""} {;#{K782 FBIST mode }
	set_case_analysis 0 [get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/fbist_mode_reg/Q]	
} elseif {[get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/fbist_mode_reg/QN -quiet] != ""} {		
	set_case_analysis 1 [get_pins  u_dftctrl/u_tcu_top/u_testmode_ctrl/fbist_mode_reg/QN]	
}		
if { ${IO_OUT_DRIVE} == "STRONG_SHARP"} {
    set DS_BIT1 0
    set DS_BIT0 0
} elseif {${IO_OUT_DRIVE} == "STRONG_MEDIUM"} {
    set DS_BIT1 0
    set DS_BIT0 1
} elseif {${IO_OUT_DRIVE} == "MEDIUM"} {
    set DS_BIT1 1
    set DS_BIT0 0
} else {
    set DS_BIT1 1
    set DS_BIT0 1
}

set_case_analysis $DS_BIT1 [get_pins u_io_ring/u_P*/DS[1]]
set_case_analysis $DS_BIT0 [get_pins u_io_ring/u_P*/DS[0]]
set_case_analysis 0 [get_pins u_io_ring/u_P*/OEN]
set_case_analysis 0 [get_pins u_io_ring/u_TMS/OEN]

##default IO input level is AL, else is TTL
if { ${IO_INPUT_LEVEL} == "AL"} {
set_case_analysis 0 [get_pins u_io_ring/u_P*/HYS_SEL[1]]
set_case_analysis 1 [get_pins u_io_ring/u_P*/HYS_SEL[0]]
set_case_analysis 0 [get_pins u_io_ring/u_P*/IEN]

} elseif { ${IO_INPUT_LEVEL} == "3P3TTL" } {

set_case_analysis 1 [get_pins u_io_ring/u_P*/HYS_SEL[1]]
set_case_analysis 1 [get_pins u_io_ring/u_P*/HYS_SEL[0]]
set_case_analysis 0 [get_pins u_io_ring/u_P*/IEN]

} elseif { ${IO_INPUT_LEVEL} == "TTL" } {

set_case_analysis 1 [get_pins u_io_ring/u_P*/HYS_SEL[1]]
set_case_analysis 0 [get_pins u_io_ring/u_P*/HYS_SEL[0]]
set_case_analysis 0 [get_pins u_io_ring/u_P*/IEN]

} 

if {[get_pins u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/vcfg_cluster1_split*/Q -quiet] != ""} {
        set_case_analysis static [get_pins u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/vcfg_cluster1_split*/Q]
} elseif {[get_pins u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/vcfg_cluster1_split*/QN -quiet] != ""} {
        set_case_analysis static [get_pins u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/vcfg_cluster1_split*/QN]
}

if {[get_pins u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/ucfg_cpusplitset_cluster1_split*/Q -quiet] != ""} {
        set_case_analysis static [get_pins u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/ucfg_cpusplitset_cluster1_split*/Q]
} elseif {[get_pins u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/ucfg_cpusplitset_cluster1_split*/QN -quiet] != ""} {
        set_case_analysis static [get_pins u_cpuss/u_uncore_flash/u_nvm_top/u_nvm_dig/u_dig_fsi/u_fsi_ucfg/u_ucfg_reg/ucfg_cpusplitset_cluster1_split*/QN]
}

## wangming add confirmed by meiwc and xuhang
set_case_analysis 0 [get_pins u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_clock_ctrl/u_bus_ram_dft/u_IDEL_Mux/S0]
set_case_analysis 0 [get_pins u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_clock_ctrl/u_bus_flash_dft/u_IDEL_Mux/S0]

#Added RTL_DFT case setting
if {$RTL_DFT} {		                                
	set biste_regs [get_cells -hier biste_p1_*_reg]	
	foreach_in_collection biste_reg $biste_regs {	
	set biste_reg_name [get_attr $biste_reg full_name]	
	set_case_analysis 0 [get_pins $biste_reg_name/Q]	
	}	
}		


##for solving loop
set_disable_timing -from CK -to Q [get_cells u_sysctrl/u_ccu_dig_top/u_ccu_ctrl/u_regfile/rgf_src_clksel*_reg*]
set_disable_timing -from CK -to QN [get_cells u_aon/u_pcu_top/u_pcu_top_aon/u_pcu_ctrl/func_stdby_mod_reg]



set_case_analysis 0 [get_pins u_sysctrl/u_ccu_dig_top/u_ccu_perhss/u_lin_mux/u_IDEL_Mux2x1/S0]
set_case_analysis static [get_pins u_sysctrl/u_ccu_dig_top/u_ccu_perhss/u_qspi_mux/u_IDEL_Mux2x1/S0]










