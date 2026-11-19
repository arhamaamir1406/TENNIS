quit -sim
vlib work
vlog +incdir+../../src ../../src/ball.v
vlog +incdir+../../src ball_tb.v
vsim work.ball_tb
do wave.do
run -all
wave zoom full
