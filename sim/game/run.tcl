quit -sim
vlib work
vlog +incdir+../../src ../../src/game.v
vlog +incdir+../../src game_tb.v
vsim work.game_tb
do wave.do
run -all
wave zoom full
