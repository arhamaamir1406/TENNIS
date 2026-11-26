quit -sim
vlib work
vlog +incdir+../../src ../../src/ball.v ../../src/player.v ../../src/game.v ../../src/top.v
vlog +incdir+../../src vga_min_sim.v top_tb.v
vsim work.top_tb
do wave.do
run -all
wave zoom full
