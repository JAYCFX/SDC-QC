## ============================================================================
## cs32k782_top.profile.tcl  --  project profile for the CS32K782 QC run
##
## Owned by the constraint project (NOT part of the SDC-QC tool repo).
## Sourced BEFORE cs32k782_top.func.tcl by sdc_eval_expand.tcl.
## Values mirror the real FC flow inputs + hierarchy constants injected by
## the project config (cross-checked against the previous evaluated output).
## ============================================================================

## ---- 1. flow inputs -------------------------------------------------------
## OPT_STAGE "fc": period_margin 0.85, timing_margin 0.03, cts_skew 0.1 (func.tcl:16)
set OPT_STAGE           fc
set TIMING_CHK          IO
set sdc_mode            func
set RTL_DFT             0
set synopsys_program_name dc_shell
## DESIGN_NAME drives every "source .../${DESIGN_NAME}.func.*.tcl" include
## (func.tcl:40-73) - leaving it unset drops the whole source chain.
set DESIGN_NAME         cs32k782_top
## corner MUST be a SHORT name: the LUT proc's common_corner_params uses
## ss/ff/ml/wc/tc keys, and func.tcl does 'dict get $common_corner_params $corner'.
## 'ss' maps to the lut_9T_ss table (setup/hold margins become REAL numbers).
set corner              ss
set FUNC_IO_MODE        Mode0_25pf_ss

## ---- 2. hierarchy constants (injected by project config) ------------------
## Wrong values silently move every constraint to non-existent pins.
set AON_TOP_HIER     u_aon/
set SYSCTRL_TOP_HIER u_sysctrl/
set PERHSS_TOP_HIER  u_perh_gtm_top/u_perh/
set HSM_TOP_HIER     u_hsm/
set DSADC_HIER       u_perh2_top/
set VADC_HIER        u_perh1_top/
set GPTIM_HIER       u_perh2_top/
set GTM_TOP_HIER     u_perh_gtm_top/u_gtm/
set QSPI0_HIER       u_perh0_top/u_qspi0_top/
set QSPI1_HIER       u_perh0_top/u_qspi1_top/
set QSPI2_HIER       u_perh0_top/u_qspi2_top/
set QSPI3_HIER       u_perh0_top/u_qspi3_top/
set IO_OUT_DRIVE     MEDIUM
set IO_INPUT_LEVEL   AL
set DIE_OPT          0
set AUTO_MODULE_OPT  0

## ---- 3. procs from missing files -----------------------------------------
## func.tcl sources ./common/common_scr/proc_obtain_max_tran_uncertainty_from_LUT.tcl
## (line 8) which does NOT exist in this workspace (the flow provides it).
## SDC-QC ships the canonical implementation as examples/lut/ - load it here
## through the intercepting source (tolerates the internal "source -e -v"):
set __SDCQC_LUT /home/fangxiang/AI/SDC-QC/examples/lut/proc_obtain_max_tran_uncertainty_from_LUT.tcl
if {[file exists $__SDCQC_LUT]} {
    source $__SDCQC_LUT
} else {
    ## fallbacks ONLY if the reference LUT is unavailable; every margin then
    ## shows up as ASSUMED in the report instead of silently wrong.
    if {[llength [info commands select_lut_array_name]] == 0} {
        proc select_lut_array_name {corner tech} { return "lut_9T" }
    }
    if {[llength [info commands interpolate_lut]] == 0} {
        proc interpolate_lut {dt ct lut} { return [list 0.05 0.02] }
    }
    set common_corner_params [dict create ss [dict create F 1.0 max_trans 5.0]]
}
unset __SDCQC_LUT
