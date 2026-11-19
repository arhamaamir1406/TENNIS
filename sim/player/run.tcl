quit -sim
vlib work
vlog +incdir+../../src ../../src/player.v
vlog +incdir+../../src player_tb.v
vsim work.player_tb
do wave.do
run -all
wave zoom full
