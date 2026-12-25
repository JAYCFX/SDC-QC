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
## Typical case: the corner/LUT proc file lives outside the SDC directory.
## Rather than letting the evaluator fail, reimplement the contract here and
## the numbers stay real. If you cannot, leave it out - the run will flag the
## command in #@@ ERROR and put a greppable placeholder in the value.
if {[llength [info commands select_lut_array_name]] == 0} {
    proc select_lut_array_name {corner tech} { return "lut_9T" }
}
if {[llength [info commands interpolate_lut]] == 0} {
    ## return {setup_margin hold_margin}
    proc interpolate_lut {dt ct lut} { return [list 0.05 0.02] }
}

## ---- 4. deliberate deviations --------------------------------------------
## Example: the workspace LUT does not cover this corner yet.
# set common_corner_params [dict create ss_0p99v_125c [dict create F 1.0 max_trans 5.0]]
