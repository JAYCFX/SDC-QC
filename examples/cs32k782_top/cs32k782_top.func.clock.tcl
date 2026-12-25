## period variable define
set 800M_period [expr ${period_margin}*1000/800.0]
set 600M_period [expr ${period_margin}*1000/600.0]
set 353.5M_period [expr ${period_margin}*1000/353.5];#change 350M to 353.5M (includes 1% deviation)
set 350M_period [expr ${period_margin}*1000/350.0]
set 303M_period [expr ${period_margin}*1000/303.0];#change 300M to 303M (includes 1% deviation)
set 300M_period [expr ${period_margin}*1000/300.0]
set 200M_period [expr ${period_margin}*1000/200.0]
set 160M_period  [expr ${period_margin}*1000/160.0]
set 125M_period [expr ${period_margin}*1000/125.0]
set 105M_period  [expr ${period_margin}*1000/105.0]
set 50M_period  [expr ${period_margin}*1000/50.0]
set 40M_period  [expr ${period_margin}*1000/40.0]
set 35M_period  [expr ${period_margin}*1000/35.0]
set 25M_period  [expr ${period_margin}*1000/25.0]
set 20M_period  [expr ${period_margin}*1000/20.0]
set 12.5M_period [expr ${period_margin}*1000/12.5]
set 10M_period  [expr ${period_margin}*1000/10.0]
set 6.25M_period [expr ${period_margin}*1000/6.25]
set 5.0M_period [expr ${period_margin}*1000/5.0]
set 140K_period  [expr ${period_margin}*1000/0.14];#change 70k to 140k

## create_clock -name XX -period XX [get_ports XX]
##source clock definition ##
#array unset source_io_clock
#set source_io_clock(lrc_clk)         "${lrc_1M_period} a2d_500k_clk"
#set source_io_clock(hrc_clk)         "${24M_period} a2d_hrc_clk"
#set source_io_clock(i2c_clk)         "${1M_period} a2d_scl"
#foreach io_clk_name [array name source_io_clock] {
#  set clk_period [lindex $source_io_clock($io_clk_name) 0]
#  set clk_source [lindex $source_io_clock($io_clk_name) 1]
#  create_clock -name $io_clk_name -period $clk_period -waveform [list 0 [expr $clk_period/2]] [get_ports $clk_source] -add
#}

create_clock -name clk_osc           -period ${40M_period}             [get_pins u_ana/u_XOSC40M/CLK_OUT] -add
create_clock -name clk_sys_pad       -period ${40M_period}             [get_ports P20_00] -add
create_clock -name clk_70k           -period ${140K_period}            [get_pins ${AON_TOP_HIER}u_aon_ana_top/u_RTCNC11_70K_100M/CLK_70K] -add
create_clock -name clk_backup        -period ${105M_period}            [get_pins ${AON_TOP_HIER}u_aon_ana_top/u_RTCNC11_70K_100M/CLK_100M] -add ;#trim section use clk_backup_4div_aon which is 50M
create_clock -name clk_pll0          -period ${303M_period}            [get_pins u_ana/u_PLLSSC660M/PLL_CLKOUT] -add
create_clock -name clk_pll1          -period ${160M_period} -waveform "0 [expr 0.4*${160M_period}]"        [get_pins u_ana/u_PLL800M/PLL_CLKOUT_P] -add
create_clock -name clk_pll2          -period ${200M_period}            [get_pins u_ana/u_PLL800M/PLL_CLKOUT_Q] -add
create_clock -name clk_swclktck_jtag -period ${20M_period}             [get_ports TCK_SWCLK] -add
create_clock -name clk_swclktck_swd  -period ${50M_period}             [get_ports TCK_SWCLK] -add 

create_clock -name SD0_ECLK_A        -period ${40M_period}             [get_pins ${PERHSS_TOP_HIER}${DSADC_HIER}u_dsadcdig0_ctrl*/u_dsadcdig_reg2adc/u_IDEL_BUF_SD_ECLK_A/u_IDEL_Buf/Y] -add
create_clock -name SD0_ECLK_B        -period ${40M_period}             [get_pins ${PERHSS_TOP_HIER}${DSADC_HIER}u_dsadcdig0_ctrl*/u_dsadcdig_reg2adc/u_IDEL_BUF_SD_ECLK_B/u_IDEL_Buf/Y] -add

create_clock -name swclk_aon         -period ${5.0M_period}            [get_ports P33_05] -add
###qspi0/1/2/3_slsi
#create_clock -name qspi0_slsi_clk0   -period ${200M_period}            [get_ports P20_11] -add
#create_clock -name qspi1_slsi_clk0   -period ${200M_period}            [get_ports P10_02] -add
#create_clock -name qspi1_slsi_clk1   -period ${200M_period}            [get_ports P11_06] -add
#create_clock -name qspi2_slsi_clk0   -period ${200M_period}            [get_ports P15_03] -add
#create_clock -name qspi2_slsi_clk1   -period ${200M_period}            [get_ports P15_08] -add
#create_clock -name qspi3_slsi_clk0   -period ${200M_period}            [get_ports P02_07] -add
#create_clock -name qspi3_slsi_clk1   -period ${200M_period}            [get_ports P22_03] -add
###qspi0/1/2/3_slave
create_clock -name qspi0_slave_clk0   -period ${12.5M_period}            [get_ports P20_11] -add
create_clock -name qspi1_slave_clk0   -period ${12.5M_period}            [get_ports P10_02] -add
create_clock -name qspi1_slave_clk1   -period ${12.5M_period}            [get_ports P11_06] -add
create_clock -name qspi2_slave_clk0   -period ${12.5M_period}            [get_ports P15_03] -add
create_clock -name qspi2_slave_clk1   -period ${12.5M_period}            [get_ports P15_08] -add
create_clock -name qspi3_slave_clk0   -period ${12.5M_period}            [get_ports P02_07] -add
create_clock -name qspi3_slave_clk1   -period ${12.5M_period}            [get_ports P22_03] -add

###xspi
create_clock -name xspi_dqs           -period ${50M_period}            [get_ports P02_00] -add 

###i2s0/1/2/3
create_clock -name i2s0_scka          -period ${6.25M_period}          [get_ports P02_00] -add
create_clock -name i2s0_sckb          -period ${6.25M_period}          [get_ports P00_00] -add
create_clock -name i2s1_scka          -period ${6.25M_period}          [get_ports P14_06] -add
create_clock -name i2s1_sckb          -period ${6.25M_period}          [get_ports P11_02] -add
create_clock -name i2s2_scka          -period ${6.25M_period}          [get_ports P20_06] -add
create_clock -name i2s2_sckb          -period ${6.25M_period}          [get_ports P22_00] -add
create_clock -name i2s3_scka          -period ${6.25M_period}          [get_ports P33_02] -add


###trng_ro_out
create_clock -name trng_ro_out_0      -period ${600M_period}           [get_pins ${HSM_TOP_HIER}u_crypto_engine_wrapper/u_osr_trng_top/u_trbg_top/u_ro/ros1/o_rornd] -add 
create_clock -name trng_ro_out_1      -period ${600M_period}           [get_pins ${HSM_TOP_HIER}u_crypto_engine_wrapper/u_osr_trng_top/u_trbg_top/u_ro/ros2/o_rornd] -add
create_clock -name trng_ro_out_2      -period ${600M_period}           [get_pins ${HSM_TOP_HIER}u_crypto_engine_wrapper/u_osr_trng_top/u_trbg_top/u_ro/ros3/o_rornd] -add
create_clock -name trng_ro_out_3      -period ${600M_period}           [get_pins ${HSM_TOP_HIER}u_crypto_engine_wrapper/u_osr_trng_top/u_trbg_top/u_ro/ros4/o_rornd] -add


## create_generated_clock -name XX -master XX -source XX -edges XX [get_pins XX] -add
source -e -v [file dirname [file normalize [info script]]]/782_generated_clock_list

set lsort_gen_clk "clk_cluster_pll0 clk_cluster_backup clk_cluster_osc clk_cluster_sysclk clk_backup_4div_dig clk_bak_4div_dig_osc clk_bak_4div_dig_sysclk clk_bus_ram_pll0 clk_bus_ram_backup clk_bus_ram_osc clk_bus_ram_sysclk clk_bus_flash_pll0 clk_bus_flash_backup clk_bus_flash_osc clk_bus_flash_sysclk clk_bus_peri_pll0 clk_bus_peri_backup clk_bus_peri_osc clk_bus_peri_sysclk clk_debug_trace_pll0 clk_debug_trace_backup clk_debug_trace_osc clk_debug_trace_sysclk clk_stm_pll0 clk_stm_backup clk_stm_osc clk_stm_sysclk VADC_G4_ADCCLK_EVEN_pll1 VADC_G5_ADCCLK_EVEN_pll1 VADC_G6_ADCCLK_EVEN_pll1 VADC_G4_ADCCLK_ODD_pll1 VADC_G5_ADCCLK_ODD_pll1 VADC_G6_ADCCLK_ODD_pll1 VADC_G4_ADCCLK_EVEN_backup VADC_G5_ADCCLK_EVEN_backup VADC_G6_ADCCLK_EVEN_backup VADC_G4_ADCCLK_ODD_backup VADC_G5_ADCCLK_ODD_backup VADC_G6_ADCCLK_ODD_backup VADC_G4_ADCCLK_osc VADC_G5_ADCCLK_osc VADC_G6_ADCCLK_osc VADC_G4_ADCCLK_sysclk VADC_G5_ADCCLK_sysclk VADC_G6_ADCCLK_sysclk clk_mcan_pll0 clk_mcan_backup clk_mcan_osc clk_mcan_sysclk clk_work_peri_pll2 clk_work_peri_backup clk_work_peri_osc clk_work_peri_sysclk clk_canfd_pll1 clk_canfd_backup clk_canfd_osc clk_canfd_sysclk clk_hsm_pll1 clk_hsm_backup clk_hsm_osc clk_hsm_sysclk cg_clk_mux_pll1 sd0_mclk_divm_pll1 cg_clk_mux_backup sd0_mclk_divm_backup cg_clk_mux_osc sd0_mclk_divm_osc cg_clk_mux_sysclk sd0_mclk_divm_sysclk sd0_tsclk_divm_pll1 sdldoclk_pll1 sdldoclk_backup sdldoclk_osc sdldoclk_sysclk clk_lin_pll1 clk_lin_backup clk_lin_osc clk_lin_sysclk clk_lin_bus_pll1 clk_lin_bus_backup clk_lin_bus_osc clk_lin_bus_sysclk clk_gtm_pll2 clk_gtm_backup clk_gtm_osc clk_gtm_sysclk clk_gtm_aru_pll2 clk_gtm_aru_backup clk_gtm_aru_osc clk_gtm_aru_sysclk clk_gtm_half_pll2 clk_gtm_half_backup clk_gtm_half_osc clk_gtm_half_sysclk clk_qspi_pll2 clk_qspi_pll1 clk_qspi_backup clk_qspi_osc clk_qspi_sysclk qspi0_clk0_out_internal_pll2 qspi0_clk0_out_internal_pll1 qspi1_clk0_out_internal_pll2 qspi1_clk0_out_internal_pll1 qspi2_clk0_out_internal_pll2 qspi2_clk0_out_internal_pll1 qspi3_clk0_out_internal_pll2 qspi3_clk0_out_internal_pll1 qspi0_clk0_out_internal_pll2_inv qspi0_master_clk00_pll2_inv qspi0_master_clk01_pll2_inv qspi1_clk0_out_internal_pll2_inv qspi1_master_clk00_pll2_inv qspi1_master_clk01_pll2_inv qspi2_clk0_out_internal_pll2_inv qspi2_master_clk00_pll2_inv qspi2_master_clk01_pll2_inv qspi2_master_clk02_pll2_inv qspi2_master_clk03_pll2_inv qspi2_master_clk04_pll2_inv qspi3_clk0_out_internal_pll2_inv qspi3_master_clk00_pll2_inv qspi3_master_clk01_pll2_inv qspi0_clk0_out_internal_pll1_inv qspi0_master_clk00_pll1_inv qspi0_master_clk01_pll1_inv qspi1_clk0_out_internal_pll1_inv qspi1_master_clk00_pll1_inv qspi1_master_clk01_pll1_inv qspi2_clk0_out_internal_pll1_inv qspi2_master_clk00_pll1_inv qspi2_master_clk01_pll1_inv qspi2_master_clk02_pll1_inv qspi2_master_clk03_pll1_inv qspi2_master_clk04_pll1_inv qspi3_clk0_out_internal_pll1_inv qspi3_master_clk00_pll1_inv qspi3_master_clk01_pll1_inv qspi0_master_clk00_pll2 qspi0_master_clk01_pll2 qspi1_master_clk00_pll2 qspi1_master_clk01_pll2 qspi2_master_clk00_pll2 qspi2_master_clk01_pll2 qspi2_master_clk02_pll2 qspi2_master_clk03_pll2 qspi2_master_clk04_pll2 qspi3_master_clk00_pll2 qspi3_master_clk01_pll2 qspi0_master_clk00_pll1 qspi0_master_clk01_pll1 qspi1_master_clk00_pll1 qspi1_master_clk01_pll1 qspi2_master_clk00_pll1 qspi2_master_clk01_pll1 qspi2_master_clk02_pll1 qspi2_master_clk03_pll1 qspi2_master_clk04_pll1 qspi3_master_clk00_pll1 qspi3_master_clk01_pll1 clk_gptim_div1_pll2 clk_gptim_div1_backup clk_gptim_div1_osc clk_gptim_div1_sysclk clk_gptim_div2_pll2 clk_gptim_div2_backup clk_gptim_div2_osc clk_gptim_div2_sysclk clk_gtim_pll2 clk_gtim_backup clk_gtim_osc clk_gtim_sysclk clk_backup_4div_aon clk_bak_4div_osc clk_bak_4div_sysclk clk_scr_div_backup clk_scr_div_osc clk_scr_div_sysclk xspi_clk_early xspi_clk xspi_clk_out_internal_a xspi_clk_out_a"





set interpin_div1 "clk_cluster_pll0 clk_cluster_backup clk_cluster_osc clk_cluster_sysclk clk_mcan_backup clk_mcan_osc clk_mcan_sysclk clk_canfd_osc clk_canfd_sysclk clk_hsm_pll1 clk_hsm_backup clk_hsm_osc clk_hsm_sysclk sd0_tsclk_divm_pll1 clk_lin_pll1 clk_lin_backup clk_lin_osc clk_lin_sysclk clk_gtm_pll2 clk_gtm_backup clk_gtm_osc clk_gtm_sysclk clk_qspi_pll2 clk_qspi_pll1 clk_qspi_backup clk_qspi_osc clk_qspi_sysclk xspi_clk_early xspi_clk"
foreach g_clk $lsort_gen_clk {
  echo "==debug1: work on $g_clk"
  set master_clk [lindex $generated_clock($g_clk) 0]
  set master_source [get_attribute [get_clocks $master_clk] sources]
  set waveform   [lindex $generated_clock($g_clk) 2]
  set clk_source [lindex $generated_clock($g_clk) 1]
  if {[sizeof_collection [get_pins -quiet $clk_source]] > 0} {
    if {[string match "$g_clk" ${interpin_div1}]} {
         create_generated_clock -name $g_clk -master_clock $master_clk -source $master_source -edges [list [lindex $waveform 0] [lindex $waveform 1] [lindex $waveform 2]] -add -combinational [get_pins $clk_source]
    } else {
        if {[string match "*_inv" $g_clk]} {
        # create_generated_clock -name $g_clk -master_clock $master_clk -source $master_source -edges [list [lindex $waveform 0] [lindex $waveform 1] [lindex $waveform 2]] -invert -add [get_pins $clk_source]
            # CLK Name with INV ,actual circuit does not have reverse structure, comfirmed by xuyk on 261022
        create_generated_clock -name $g_clk -master_clock $master_clk -source $master_source -edges [list [lindex $waveform 0] [lindex $waveform 1] [lindex $waveform 2]] -add [get_pins $clk_source]

      } else {
         create_generated_clock -name $g_clk -master_clock $master_clk -source $master_source -edges [list [lindex $waveform 0] [lindex $waveform 1] [lindex $waveform 2]] -add [get_pins $clk_source]
      }
    }
  } else {
      if {[string match "*_inv" $g_clk]} {
          # CLK Name with INV ,actual circuit does not have reverse structure, comfirmed by xuyk on 261022
         #create_generated_clock -name $g_clk -master_clock $master_clk -source $master_source -edges [list [lindex $waveform 0] [lindex $waveform 1] [lindex $waveform 2]] -invert -add -combinational [get_ports $clk_source]
          create_generated_clock -name $g_clk -master_clock $master_clk -source $master_source -edges [list [lindex $waveform 0] [lindex $waveform 1] [lindex $waveform 2]] -add -combinational [get_ports $clk_source]
      } else {
         create_generated_clock -name $g_clk -master_clock $master_clk -source $master_source -edges [list [lindex $waveform 0] [lindex $waveform 1] [lindex $waveform 2]] -add -combinational [get_ports $clk_source]
      }
  }
}










