## ============================================================================
## sdc_profile.example.tcl  --  COPY THIS AND EDIT FOR YOUR PROJECT
##
## The profile is sourced BEFORE the entry SDC script. Everything the flow
## would normally hand over belongs here:
##   1. flow inputs the scripts read but never set (OPT_STAGE, TIMING_CHK, ...)
##   2. hierarchy constants injected by the config / makefile
##   3. procs whose defining files are NOT in your workspace
##   4. any deliberate deviation you want the QC report to reflect
##
## Anything you do NOT set here and the scripts never set either shows up as
##     #@@ ASSUME  x = __UNSET_x__  :: auto-detected ...
## so an unset variable can never silently become a plausible-looking number.
##
## Run:  tclsh sdc_eval_expand.tcl -entry <entry.tcl> -profile <this file>
## ============================================================================

## ---- 1. flow inputs -------------------------------------------------------
## Pick exactly the stage your run uses; the periods/margins depend on it.
## Values below are examples from a real FC flow (OPT_STAGE in {dc,dct,fc,...}).
set OPT_STAGE           fc
set TIMING_CHK          IO
set sdc_mode            func
set RTL_DFT             0
set synopsys_program_name dc_shell
set corner              ss_0p99v_125c

## IO mode selector: picks the per-mode IO delay tables
if {![info exists FUNC_IO_MODE]} { set FUNC_IO_MODE Mode0_25pf_ss }

## ---- 2. hierarchy constants ----------------------------------------------
## These are normally injected by the project config before the SDC entry.
## Only pin paths depend on them, but a wrong value silently moves every
## constraint to a non-existent pin -> the tool reports nothing.
set AON_TOP_HIER     u_aon/
set SYSCTRL_TOP_HIER u_sysctrl/

## ---- 3. procs from missing files -----------------------------------------
## The canonical implementation is shipped in this repo under examples/lut/:
##   proc_obtain_max_tran_uncertainty_from_LUT.tcl   (+ lut.tcl)
## It defines select_lut_array_name / interpolate_lut and sets
## common_corner_params for real corners (tc/ss/ff/ml/... short names).
##
## Load it through the evaluator's intercepting source (which tolerates the
## internal "source -e -v" tool syntax). A profile is sourced in quiet mode,
## so nothing from this file leaks into the flattened output.
## FIXME: point this at your checkout of SDC-QC (or your project's copy):
set __SDCQC_LUT /home/fangxiang/AI/SDC-QC/examples/lut/proc_obtain_max_tran_uncertainty_from_LUT.tcl
if {[file exists $__SDCQC_LUT]} {
    source $__SDCQC_LUT
} else {
    ## Copy your project's real LUT proc path into $__SDCQC_LUT above, or
    ## rely on the fallbacks below - the evaluator will then mark every
    ## margin as ASSUMED so nothing is silently wrong.
    if {[llength [info commands select_lut_array_name]] == 0} {
        proc select_lut_array_name {corner tech} { return "lut_9T" }
    }
    if {[llength [info commands interpolate_lut]] == 0} {
        proc interpolate_lut {dt ct lut} { return [list 0.05 0.02] }
    }
    set common_corner_params [dict create ss [dict create F 1.0 max_trans 5.0]]
}
unset __SDCQC_LUT

## ---- 4. deliberate deviations --------------------------------------------
## Example: the workspace LUT does not cover this corner yet.
# set common_corner_params [dict create ss_0p99v_125c [dict create F 1.0 max_trans 5.0]]
