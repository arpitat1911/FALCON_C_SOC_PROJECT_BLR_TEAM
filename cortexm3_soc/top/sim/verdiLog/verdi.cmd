simSetSimulator "-vcssv" -exec \
           "/remote/vgvips1/globaluser/arpitat/c_soc_prj4/FALCON-C-SoC-PROJECT/cortexm3_soc/top/sim/simv" \
           -args "+UVM_TESTNAME=ahb_base_test"
debImport "-dbdir" \
          "/remote/vgvips1/globaluser/arpitat/c_soc_prj4/FALCON-C-SoC-PROJECT/cortexm3_soc/top/sim/simv.daidir"
debLoadSimResult \
           /remote/vgvips1/globaluser/arpitat/c_soc_prj4/FALCON-C-SoC-PROJECT/cortexm3_soc/top/sim/test_top.fsdb
wvCreateWindow
wvRestoreSignal -win $_nWave2 \
           "/remote/pviphome01/pritp/c_soc_prj4/FALCON-C-SoC-PROJECT/cortexm3_soc/top/sim/signal.rc" \
           -overWriteAutoAlias on -appendSignals on
verdiDockWidgetMaximize -dock windowDock_nWave_2
wvSelectGroup -win $_nWave2 {ICODE(S0)}
wvExpandGroup -win $_nWave2 "ICODE\(S0\)"
wvSelectGroup -win $_nWave2 {ICODE(S0)}
wvCollapseGroup -win $_nWave2 "ICODE\(S0\)"
wvSelectGroup -win $_nWave2 {DCODE(S1)}
wvSelectSignal -win $_nWave2 {( "DCODE(S1)" 1 )} 
wvSetSearchMode -win $_nWave2 -value ff0
wvSearchNext -win $_nWave2
wvSearchNext -win $_nWave2
wvSearchNext -win $_nWave2
wvSearchPrev -win $_nWave2
wvSearchNext -win $_nWave2
wvSearchPrev -win $_nWave2
wvScrollDown -win $_nWave2 7
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 17
wvSelectGroup -win $_nWave2 {BUS_MAX_APB_UART_(M2)}
wvSelectGroup -win $_nWave2 {BUS_MAX_APB_UART_(M2)}
wvScrollDown -win $_nWave2 52
wvScrollUp -win $_nWave2 43
wvSetCursor -win $_nWave2 12858.826594 -snap {("BUS_MAX_APB_UART_(M2)" 1)}
wvSetCursor -win $_nWave2 12916.393359 -snap {("BUS_MAX_APB_UART_(M2)" 9)}
verdiWindowResize -win $_Verdi_1 "9" "32" "1518" "775"
