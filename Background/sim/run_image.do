# Working design (image.v) - run from the sim folder:  do run_image.do
transcript on
if {[file exists work]} { vdel -lib work -all }
vlib work

vlog -work work ../vga_adapter.v ../vga_address_translator.v ../vga_controller.v ../vga_pll.v
vlog -work work image_sim.v
vlog -work work ../ModelSim/tb_image.v

vsim -voptargs=+acc -L altera_mf_ver work.tb_image

add wave -radix unsigned /tb_image/CLOCK_50
add wave -radix binary   /tb_image/SW
add wave                 /tb_image/frametick
add wave -radix unsigned /tb_image/DUT/y_Q
add wave -radix unsigned /tb_image/DUT/stage
add wave -radix unsigned /tb_image/DUT/x
add wave -radix unsigned /tb_image/DUT/y
add wave -radix unsigned /tb_image/DUT/cx
add wave -radix unsigned /tb_image/DUT/cx_l
add wave -radix unsigned /tb_image/DUT/p1x
add wave -radix unsigned /tb_image/DUT/p1x_l
add wave -radix unsigned /tb_image/DUT/sp1x
add wave -radix unsigned /tb_image/DUT/sp1y
add wave -radix unsigned /tb_image/DUT/bx
add wave -radix unsigned /tb_image/DUT/by
add wave -radix unsigned /tb_image/DUT/colour_sel
add wave -radix hex      /tb_image/DUT/p1c
add wave -radix hex      /tb_image/DUT/VGA/color
add wave -radix hex      /tb_image/DUT/bc
add wave                 /tb_image/DUT/VGA/write

config wave -signalnamewidth 1
run 6ms
wave zoom full
