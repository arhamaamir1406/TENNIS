# Run from the sim folder:  do run.do
transcript on
if {[file exists work]} { vdel -lib work -all }
vlib work

vlog -work work ../vga_adapter.v ../vga_address_translator.v ../vga_controller.v ../vga_pll.v
vlog -work work debug.v
vlog -work work tb_vga.v

vsim -voptargs=+acc -L altera_mf_ver work.tb_vga

add wave -radix unsigned /tb_vga/CLOCK_50
add wave -radix binary   /tb_vga/KEY
add wave -radix unsigned /tb_vga/DUT/y_Q
add wave -radix unsigned /tb_vga/DUT/stage
add wave -radix unsigned /tb_vga/DUT/x
add wave -radix unsigned /tb_vga/DUT/y
add wave -radix unsigned /tb_vga/DUT/scx
add wave -radix unsigned /tb_vga/DUT/scy
add wave -radix unsigned /tb_vga/DUT/sbuildings_x
add wave -radix unsigned /tb_vga/DUT/sbuildings_y
add wave -radix unsigned /tb_vga/DUT/colour_sel
add wave -radix hex      /tb_vga/DUT/VGA/color
add wave                 /tb_vga/DUT/VGA/write

run 3ms
wave zoom full
