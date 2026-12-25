
if { ${FUNC_IO_MODE} == "Mode0_25pf_ss" } {

    set_load 25 [all_outputs] 
    set IO_OUT_DRIVE "STRONG_SHARP"
	set IO_INPUT_LEVEL "AL"

    set qspi_io_chk_en "1"
    set i2s_io_chk_en "1"
    set dbg_io_chk_en "1"

} elseif { ${FUNC_IO_MODE} == "Mode1_50pf_ss"} {

    set_load 50 [all_outputs]
    set IO_OUT_DRIVE "STRONG_SHARP"
	set IO_INPUT_LEVEL "AL"

    set qspi_io_chk_en "0"
    set i2s_io_chk_en "1"
    set dbg_io_chk_en "1"

} elseif { ${FUNC_IO_MODE} == "Mode2_50pf_sm"} {

    set_load 50 [all_outputs]
    set IO_OUT_DRIVE "STRONG_MEDIUM"
	set IO_INPUT_LEVEL "AL"

    set qspi_io_chk_en "1"
    set i2s_io_chk_en "1"
    set dbg_io_chk_en "1"

} elseif { ${FUNC_IO_MODE} == "Mode3_50pf_m"} {

    set_load 50 [all_outputs]
    set IO_OUT_DRIVE "MEDIUM"
	set IO_INPUT_LEVEL "AL"

    set qspi_io_chk_en "1"
    set i2s_io_chk_en "1"
    set dbg_io_chk_en "1"

} elseif { ${FUNC_IO_MODE} == "Mode4_rgmii" } {

    set_load 15 [all_outputs]
    set IO_OUT_DRIVE "RGMII"
	set IO_INPUT_LEVEL "GETH_RGMII"

    set qspi_io_chk_en "0"
    set i2s_io_chk_en "1"
    set dbg_io_chk_en "0"

} else { 

    set_load 25 [all_outputs]
    set IO_OUT_DRIVE "STRONG_SHARP"
	set IO_INPUT_LEVEL "AL"

    set qspi_io_chk_en "1"
    set i2s_io_chk_en "1"
    set dbg_io_chk_en "1"
}




if {${TIMING_CHK} == "NOIO"} {

} else {
	if {$qspi_io_chk_en} {
	source -e -v [file dirname [file normalize [info script]]]/qspi_top.master.cons.tcl
	source -e -v [file dirname [file normalize [info script]]]/qspi_top.slave.cons.tcl
	}
    if {$i2s_io_chk_en} {
#	source -e -v [file dirname [file normalize [info script]]]/i2s.master.cons.tcl
#	source -e -v [file dirname [file normalize [info script]]]/i2s.slave.cons.tcl
	}

	if {$dbg_io_chk_en} {
	source -e -v [file dirname [file normalize [info script]]]/JTAG_AUR_io_constraint_for_TOP.sdc
	source -e -v [file dirname [file normalize [info script]]]/xspi.IO_constraint.tcl
}
}
#source -e -v $env(DEBUG_TRACE_SS_PATH)/platform/input/constraints/JTAG_AUR_io_constraint_for_TOP.sdc


#set_load 25 [all_outputs]
#set_input_transition 0.3 [all_inputs]
set_input_transition 1 [all_inputs]
