onerror {resume}
add wave -label SW9_reset      {/top_tb/SW[9]}
add wave -label KEY3_player1   {/top_tb/KEY[3]}
add wave -label KEY0_player2   {/top_tb/KEY[0]}
add wave -label frametick      /top_tb/dut/frametick
add wave -label frame          -radix unsigned /top_tb/frame
add wave -divider "4 s start wait"
add wave -label startcount     -radix unsigned /top_tb/dut/startcount
add wave -label game_reset     /top_tb/dut/reset
add wave -divider "physics (pixels, y = 0 is the top of the screen)"
add wave -label ballx -radix unsigned /top_tb/dut/ballx
add wave -label bally -radix unsigned /top_tb/dut/bally
add wave -label p1y   -radix unsigned /top_tb/dut/p1y
add wave -label p2y   -radix unsigned /top_tb/dut/p2y
add wave -divider "referee"
add wave -label p1scores   /top_tb/dut/p1scores
add wave -label p2scores   /top_tb/dut/p2scores
add wave -label serve      /top_tb/dut/serve
add wave -label score1     -radix unsigned /top_tb/dut/score1
add wave -label score2     -radix unsigned /top_tb/dut/score2
add wave -divider "board outputs"
add wave -label HEX5_shows   -radix ascii /top_tb/hex5shows
add wave -label HEX4to1_shows -radix ascii /top_tb/middleshows
add wave -label HEX0_shows   -radix ascii /top_tb/hex0shows
add wave -label gameover     /top_tb/dut/gameover
add wave -label winner       /top_tb/dut/winner
add wave -label LEDR9_p1_won {/top_tb/LEDR[9]}
add wave -label LEDR0_p2_won {/top_tb/LEDR[0]}
add wave -divider "screen (what it grabs each frame)"
add wave -label drawn_ballx -radix unsigned /top_tb/dut/screen/bx
add wave -label drawn_bally -radix unsigned /top_tb/dut/screen/by
add wave -label drawn_p1y   -radix unsigned /top_tb/dut/screen/p1y
add wave -label drawn_p2y   -radix unsigned /top_tb/dut/screen/p2y
