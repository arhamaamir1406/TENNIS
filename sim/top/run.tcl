quit -sim
vlib work
vlog +incdir+../../src ../../src/ball.v ../../src/player.v ../../src/top.v
vlog ../../Background/background.v
vlog +incdir+../../src vga_adapter_sim.v top_tb.v
vsim work.top_tb
do wave.do
run -all
wave zoom full
