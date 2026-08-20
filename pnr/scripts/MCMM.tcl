### Loading MCMM ###

remove_modes -all
remove_corners -all
remove_scenarios -all

### Mode ###

create_mode func
current_mode
create_clock -name clk -period 4 [get_ports clk]

### Corner - 1 ###

create_corner ss0p585vm40c
current_corner
set_parasitic_parameters -early_spec maxTLU -late_spec maxTLU -corners ss0p585vm40c
set_process_number 0.50 -corners ss0p585vm40c
set_temperature -40 -corners ss0p585vm40c

set_voltage 0.65  -object_list VDD -corners ss0p585vm40c
set_voltage 0.585  -object_list VDDL -corners ss0p585vm40c
set_voltage 0.715  -object_list VDDM -corners ss0p585vm40c
set_voltage 0.88  -object_list VDDH -corners ss0p585vm40c
set_voltage 0.0  -object_list VSS -corners ss0p585vm40c

# set_voltage 0.515  0.515 -object_list VDDL_spi_gated -corners ss0p585vm40c
# set_voltage 0.515  0.515 -object_list VDD_uart_gated -corners ss0p585vm40c

### Corner - 2 ###

create_corner ff0p715v125c
current_corner
set_parasitic_parameters -early_spec minTLU -late_spec minTLU -corners ff0p715v125c
set_process_number 1.50 -corners ff0p715v125c
set_temperature 125 -corners ff0p715v125c

set_voltage 0.65   -object_list VDD -corners ff0p715v125c
set_voltage 0.585   -object_list VDDL -corners ff0p715v125c
set_voltage 0.715   -object_list VDDM -corners ff0p715v125c
set_voltage 0.88   -object_list VDDH -corners ff0p715v125c
set_voltage 0.0   -object_list VSS -corners ff0p715v125c

# set_voltage 0.515  0.515 -object_list VDDL_spi_gated -corners ff0p715v125c
# set_voltage 0.515  0.515 -object_list VDD_uart_gated -corners ff0p715v125c

### Corner - 3 ###

create_corner tt0p65v25c
current_corner
set_parasitic_parameters -early_spec maxTLU -late_spec maxTLU -corners tt0p65v25c
set_process_number 1.00 -corners tt0p65v25c
set_temperature 25 -corners tt0p65v25c

set_voltage 0.65   -object_list VDD -corners tt0p65v25c
set_voltage 0.585   -object_list VDDL -corners tt0p65v25c
set_voltage 0.715  -object_list VDDM -corners tt0p65v25c
set_voltage 0.88  -object_list VDDH -corners tt0p65v25c
set_voltage 0.0  -object_list VSS -corners tt0p65v25c

# set_voltage 0.515  0.515 -object_list VDDL_spi_gated -corners tt0p65v25c
# set_voltage 0.515  0.515 -object_list VDD_uart_gated -corners tt0p65v25c

### Corner - 4 ###

create_corner tt0p8v25c
current_corner
set_parasitic_parameters -early_spec maxTLU -late_spec maxTLU -corners tt0p8v25c
set_process_number 1.00 -corners tt0p8v25c
set_temperature 25 -corners tt0p8v25c

set_voltage 0.65 -object_list VDD -corners tt0p8v25c
set_voltage 0.585 -object_list VDDL -corners tt0p8v25c
set_voltage 0.715 -object_list VDDM -corners tt0p8v25c
set_voltage 0.88  -object_list VDDH -corners tt0p8v25c
set_voltage 0.0 -object_list VSS -corners tt0p8v25c

# set_voltage 0.515  0.515 -object_list VDDL_spi_gated -corners tt0p8v25c
# set_voltage 0.515  0.515 -object_list VDD_uart_gated -corners tt0p8v25c

### Scenario - 1 ###

create_scenario -mode func -corner ss0p585vm40c
current_scenario
set_input_delay -clock clk 0.75 [all_inputs]
set_output_delay -clock clk 0.75 [all_outputs]
set_max_capacitance 100 [current_design]

set_max_transition 0.1 [current_design]
set_load -pin_load 0.004 [all_outputs]
#set_scenario_status func::ss0p585vm40c -hold false
set_max_fanout 20 [current_design]

### Scenario - 2 ###


create_scenario -mode func -corner ff0p715v125c
current_scenario
set_input_delay -clock clk 0.75 [all_inputs]
set_output_delay -clock clk 0.75 [all_outputs]
set_max_capacitance 100 [current_design]

set_max_transition 0.1 [current_design]
set_load -pin_load 0.004 [all_outputs]
#set scerio status func::ff0p715v125c -hold false   
set_max_fanout 20 [current_design]

### Scenario - 3 ###


create_scenario -mode func -corner tt0p65v25c
current_scenario
set_input_delay -clock clk 0.75 [all_inputs]
set_output_delay -clock clk 0.75 [all_outputs]
set_max_capacitance 100 [current_design]

set_max_transition 0.1 [current_design]
set_load -pin_load 0.004 [all_outputs]
# set_scenario_status func::tt0p65v25c -hold false
set_max_fanout 20 [current_design]

### Scenario - 4 ###


create_scenario -mode func -corner tt0p8v25c
current_scenario
set_input_delay -clock clk 0.75 [all_inputs]
set_output_delay -clock clk 0.75 [all_outputs]


set_max_capacitance 100 [current_design]
set_max_transition 0.1 [current_design]
set_load -pin_load 0.004 [all_outputs]
# set_scenario_status func::tt0p8v25c -hold false
set_max_fanout 20 [current_design]

report_scenarios


