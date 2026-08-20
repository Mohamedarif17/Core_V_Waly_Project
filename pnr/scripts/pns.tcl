remove_pg_strategies -all
remove_pg_patterns -all
remove_pg_regions -all
remove_pg_via_master_rules -all
remove_pg_strategy_via_rules -all
remove_routes -net_types {power ground} -ring -stripe -macro_pin_connect -lib_cell_pin_connect > /dev/null
remove_routes -stripe
remove_routes -lib_cell_pin_connect
connect_pg_net

####################
# DEFAULT_VA  IO_IF/pd_io SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/spi_synth/pd_spi_gated SOC_CORE/uncore_synth/uart_synth/pd_uart_gated core uncore_sys  
############
###ring_creation##
create_pg_ring_pattern ring_pattern -horizontal_layer M9 \
   -horizontal_width {3.5} -horizontal_spacing {3.5} \
   -vertical_layer M8 -vertical_width {3.5} -vertical_spacing {3.5}
set_pg_strategy core_ring \
   -pattern {{name: ring_pattern} \
   {nets: {VDD VSS VDDH VDDM VDDL}} {offset: {1.5 1.5}}} -core -extension {{nets:VDD VSS VDDH VDDM VDDL} {side:1} {direction:T} {stop:design_boundary_and_generate_pin}}
compile_pg -strategies core_ring
#################### Macro_ring_creation #############################
#set_pg_via_master_rule pgvia_6x7 -via_array_dimension {4 5} -cut_spacing {0.070 0.050}

set all_macros [get_flat_cells -filter "is_hard_macro==true"]

foreach d $all_macros {
create_pg_ring_pattern RR_macro -horizontal_layer M9 -horizontal_width {0.2} -horizontal_spacing {0.4} -vertical_layer M8 -vertical_width {0.2} -vertical_spacing {0.4}
set_pg_strategy AA -macros $d -pattern {{pattern: RR_macro} {nets:{VDD VSS}} {offset:{0.1 0.1}}}
} 
compile_pg -strategies AA
########## Macro connection ####################################

create_pg_macro_conn_pattern macro_con -pin_conn_type ring_pin -layers {M9 M8} -width {0.4 0.4} -number 4 -spacing {5}
set_pg_strategy macro_pin -macros $all_macros -pattern {{pattern:macro_con} {nets:{VDD VSS}}}
compile_pg -strategies macro_pin -ignore_drc

###########################################################################

###rail_creation##
#remove_routes -lib_cell_pin_connect
###spi##
create_pg_std_cell_conn_pattern rail_spi -layers {M1} -rail_width 0.06

set_pg_strategy rail_spigate -voltage_areas SOC_CORE/uncore_synth/spi_synth/pd_spi_gated -pattern {{name: rail_spi} {nets: {VDD VSS}}} \
-blockage {{nets: VDDH VDDL VDDM }{voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/uart_synth/pd_uart_gated core uncore_sys}}

set_pg_strategy_via_rule rail_via_rule -via_rule \
                         {{intersection: adjacent} {via_master: DEFAULT}}
compile_pg -strategies {rail_spigate} -via_rule rail_via_rule 

###uart##

create_pg_std_cell_conn_pattern rail_uart -layers {M1} -rail_width 0.06

set_pg_strategy rail_uartgate -voltage_areas SOC_CORE/uncore_synth/uart_synth/pd_uart_gated -pattern {{name: rail_uart} {nets: {VDD VSS}}} \
-blockage {{nets: VDDH VDDM VDDL }{voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/spi_synth/pd_spi_gated core uncore_sys }}

set_pg_strategy_via_rule rail_via_rule -via_rule \
                         {{intersection: adjacent} {via_master: DEFAULT}}

compile_pg -strategies {rail_uartgate} -via_rule rail_via_rule

###Bridge##

create_pg_std_cell_conn_pattern rail_bridge -layers {M1} -rail_width 0.06

set_pg_strategy bridge -voltage_areas SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge -pattern {{name: rail_bridge} {nets: {VDD VSS}}} \
-blockage {{nets: VDDH VDDM VDDL } {voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/spi_synth/pd_spi_gated SOC_CORE/uncore_synth/uart_synth/pd_uart_gated core uncore_sys }}

set_pg_strategy_via_rule rail_via_rule -via_rule \
                         {{intersection: adjacent} {via_master: DEFAULT}}
compile_pg -strategies bridge -via_rule rail_via_rule 

###pd_uncore##
create_pg_std_cell_conn_pattern pd_uncore -layers {M1} -rail_width 0.06

set_pg_strategy uncore -voltage_areas SOC_CORE/uncore_synth/pd_uncore -pattern {{name: pd_uncore} {nets: {VDD VSS}}} \
-blockage {{nets: VDDH VDDM VDDL } {voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/spi_synth/pd_spi_gated SOC_CORE/uncore_synth/uart_synth/pd_uart_gated core uncore_sys }}

set_pg_strategy_via_rule rail_via_rule -via_rule \
                         {{intersection: adjacent} {via_master: DEFAULT}}
compile_pg -strategies uncore -via_rule rail_via_rule 

###pd_soc_top##

create_pg_std_cell_conn_pattern soc_top -layers {M1} -rail_width 0.06

set_pg_strategy pd_soc_top -voltage_areas SOC_CORE/pd_soc_top -pattern {{name: soc_top} {nets: {VDD VSS}}} \
-blockage {{nets: VDDH VDDM VDDL } {voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/uncore_synth/pd_uncore  SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/spi_synth/pd_spi_gated SOC_CORE/uncore_synth/uart_synth/pd_uart_gated core uncore_sys }}

set_pg_strategy_via_rule rail_via_rule -via_rule \
                         {{intersection: adjacent} {via_master: DEFAULT}}
compile_pg -strategies pd_soc_top -via_rule rail_via_rule 

###io###
create_pg_std_cell_conn_pattern io_int -layers {M1} -rail_width 0.06

set_pg_strategy io -voltage_areas IO_IF/pd_io -pattern {{name: io_int} {nets: {VDD VSS}}} \
-blockage {{nets: VDDH VDDM VDDL } {voltage_areas: DEFAULT_VA SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/spi_synth/pd_spi_gated SOC_CORE/uncore_synth/uart_synth/pd_uart_gated core uncore_sys }}

set_pg_strategy_via_rule rail_via_rule -via_rule \
                         {{intersection: adjacent} {via_master: DEFAULT}}
compile_pg -strategies io -via_rule rail_via_rule 

###uncore_sys###
create_pg_std_cell_conn_pattern uncore_sys -layers {M1} -rail_width 0.06

set_pg_strategy un_sys -voltage_areas uncore_sys -pattern {{name: uncore_sys} {nets: {VDD VSS}}} \
-blockage {{nets: VDDH VDDM VDDL } {voltage_areas: DEFAULT_VA SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/spi_synth/pd_spi_gated SOC_CORE/uncore_synth/uart_synth/pd_uart_gated core IO_IF/pd_io  }}

set_pg_strategy_via_rule rail_via_rule -via_rule \
                         {{intersection: adjacent} {via_master: DEFAULT}}
compile_pg -strategies un_sys -via_rule rail_via_rule 

###core##
create_pg_std_cell_conn_pattern rail_core -layers {M1} -rail_width 0.06

set_pg_strategy core_rail -voltage_areas core -pattern {{name: rail_core} {nets: {VDD VSS}}} -blockage {placement_blockage: all }
set_pg_strategy_via_rule rail_via_rule -via_rule \
                         {{intersection: adjacent} {via_master: DEFAULT}}
compile_pg -strategies core_rail  

###soc_top_default###
create_pg_std_cell_conn_pattern default -layers {M1} -rail_width 0.06

set_pg_strategy top -voltage_areas DEFAULT_VA -pattern {{name: default} {nets: {VDD VSS}}} \
-blockage {{nets: VDDH VDDM VDDL } {voltage_areas: uncore_sys SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/spi_synth/pd_spi_gated SOC_CORE/uncore_synth/uart_synth/pd_uart_gated core IO_IF/pd_io  }}

set_pg_strategy_via_rule rail_via_rule -via_rule \
                         {{intersection: adjacent} {via_master: DEFAULT}}
compile_pg -strategies top -via_rule rail_via_rule 


#######Mesh_creation####
###spi###
#remove_routes -stripe

create_pg_mesh_pattern mesh_pattern1 \
   -layers {{{vertical_layer: M6} {width: 0.2}\
             {pitch: 10} {offset: 5} {spacing: interleaving}}\
            {{horizontal_layer: M7} {width: 0.2}\
            {pitch: 12} {offset: 4.5} {spacing:interleaving} }}  -via_rule { {intersection: adjacent} {via_master: default}}

set_pg_strategy spi_mesh \
   -pattern {{name: mesh_pattern1} \
             {nets: VDD VSS}} -voltage_areas {SOC_CORE/uncore_synth/spi_synth/pd_spi_gated} \
   -blockage {{voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/uart_synth/pd_uart_gated core uncore_sys}} \
   -extension {{nets: VDD VSS} {direction: L} {side: 1} {stop: outermost_ring}}
   
compile_pg -strategies spi_mesh 

###uart###

#remove_routes -stripe

create_pg_mesh_pattern mesh_pattern2 \
   -layers {{{vertical_layer: M6} {width: 0.2}\
             {pitch: 10} {offset: 5} {spacing: interleaving}}\
            {{horizontal_layer: M7} {width: 0.1}\
            {pitch: 9} {offset: 4.5} {spacing:interleaving} }}  -via_rule { {intersection: adjacent} {via_master: default}}

set_pg_strategy uart_mesh \
   -pattern {{name: mesh_pattern2} \
             {nets: VDD VSS}} -voltage_areas {SOC_CORE/uncore_synth/uart_synth/pd_uart_gated} \
   -blockage {{voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/spi_synth/pd_spi_gated core uncore_sys}} \
   -extension {{nets: VDD VSS} {direction: L} {side: 1} {stop: outermost_ring}}
   
compile_pg -strategies uart_mesh 

###bridge###
#remove_routes -stripe

create_pg_mesh_pattern mesh_pattern3 \
   -layers {{{vertical_layer: M6} {width: 0.2}\
             {pitch: 10} {offset: 5} {spacing: interleaving}}\
            {{horizontal_layer: M7} {width: 0.1}\
            {pitch: 9} {offset: 4.5} {spacing:interleaving} }}  -via_rule { {intersection: adjacent} {via_master: default}}

set_pg_strategy bridge_mesh \
   -pattern {{name: mesh_pattern3} \
             {nets: VDD VSS}} -voltage_areas {SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge} \
   -blockage {{voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/uart_synth/pd_uart_gated SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/spi_synth/pd_spi_gated core uncore_sys}} \
   -extension {{nets: VDD VSS} {direction: L} {side: 1} {stop: outermost_ring}}
   
compile_pg -strategies bridge_mesh 

####pd_uncore###
#remove_routes -stripe

create_pg_mesh_pattern mesh_pattern4 \
   -layers {{{vertical_layer: M6} {width: 0.2}\
             {pitch: 6} {offset: 2} {spacing: interleaving}}\
            {{horizontal_layer: M7} {width: 0.2}\
            {pitch: 6} {offset: 2} {spacing:interleaving} }}  -via_rule { {intersection: adjacent} {via_master: default}}

set_pg_strategy uncore_mesh \
   -pattern {{name: mesh_pattern4} \
             {nets: VDD VSS}} -voltage_areas {SOC_CORE/uncore_synth/pd_uncore} \
   -blockage {{voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/uart_synth/pd_uart_gated SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/spi_synth/pd_spi_gated core uncore_sys}} \
   -extension {{nets: VDD VSS} {direction: L} {side: 1} {stop: outermost_ring}}
   
compile_pg -strategies uncore_mesh 

####pd_soc_top###
#remove_routes -stripe

create_pg_mesh_pattern mesh_pattern5 \
   -layers {{{vertical_layer: M6} {width: 0.2}\
             {pitch: 6} {offset: 2} {spacing: interleaving}}\
            {{horizontal_layer: M7} {width: 0.2}\
            {pitch: 6} {offset: 2} {spacing:interleaving} }}  -via_rule { {intersection: adjacent} {via_master: default}}

set_pg_strategy top_mesh \
   -pattern {{name: mesh_pattern5} \
             {nets: VDD VSS}} -voltage_areas {SOC_CORE/pd_soc_top} \
   -blockage {{voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/uart_synth/pd_uart_gated SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/spi_synth/pd_spi_gated core uncore_sys}} \
   -extension {{nets: VDD VSS} {direction: L} {side: 1} {stop: outermost_ring}}
   
compile_pg -strategies top_mesh 

###io###
#create_voltage_area -power_domains IO_IF/pd_io -region {{{160.000 160.000} {167.000 167.000}}} -guard_band {{1 1}}

#remove_routes -stripe

create_pg_mesh_pattern mesh_pattern6 \
   -layers {{{vertical_layer: M6} {width: 0.2}\
             {pitch: 6} {offset: 2} {spacing: interleaving}}\
            {{horizontal_layer: M7} {width: 0.2}\
            {pitch: 6} {offset: 2} {spacing:interleaving} }}  -via_rule { {intersection: adjacent} {via_master: default}}

set_pg_strategy io_mesh \
   -pattern {{name: mesh_pattern6} \
             {nets: VDD VSS}} -voltage_areas {IO_IF/pd_io} \
   -blockage {{voltage_areas: DEFAULT_VA SOC_CORE/pd_soc_top SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/uart_synth/pd_uart_gated SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/spi_synth/pd_spi_gated core uncore_sys }} \
   -extension {{nets: VDD VSS} {direction: L} {side: 1} {stop: outermost_ring }}
   
compile_pg -strategies io_mesh 

####uncore_sys###-
#remove_routes -stripe

create_pg_mesh_pattern mesh_pattern7 \
   -layers {{{vertical_layer: M6} {width: 0.2}\
             {pitch: 6} {offset: 2} {spacing: interleaving}}\
            {{horizontal_layer: M7} {width: 0.2}\
            {pitch: 6} {offset: 2} {spacing:interleaving} }}  -via_rule { {intersection: adjacent} {via_master: default}}

set_pg_strategy un_sys_mesh \
   -pattern {{name: mesh_pattern7} \
             {nets: VDD VSS}} -voltage_areas {uncore_sys} \
   -blockage {{voltage_areas: DEFAULT_VA IO_IF/pd_io SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/uart_synth/pd_uart_gated SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/spi_synth/pd_spi_gated core SOC_CORE/pd_soc_top}} \
   -extension {{nets: VDD VSS} {direction: L} {side: 1} {stop: outermost_ring}}
   
compile_pg -strategies un_sys_mesh 

###core###
#remove_routes -stripe
create_pg_mesh_pattern mesh_pattern8 \
   -layers {{{vertical_layer: M6} {width: 0.2}\
             {pitch: 18} {offset: 7} {spacing: interleaving} }\
            {{horizontal_layer: M7} {width: 0.2}\
            {pitch: 10} {offset: 5} {spacing:interleaving} {trim: true}}}  -via_rule { {intersection: adjacent} {via_master: default}}
set_pg_strategy core_mesh \
   -pattern {{name: mesh_pattern8} \
             {nets: VDD VSS}} -voltage_areas {core} \
    -extension {{nets: VDD VSS} {direction: B R}{stop: outermost_ring}} \
    -blockage { {nets: VDD VSS} {macros: $all_macros }}
compile_pg -strategies core_mesh 


###soc_top_default###
#remove_routes -stripe

create_pg_mesh_pattern mesh_pattern9 \
   -layers {{{vertical_layer: M6} {width: 0.2}\
             {pitch: 10} {offset: 5} {spacing: interleaving}}\
            {{horizontal_layer: M7} {width: 0.2}\
            {pitch: 10} {offset: 5} {spacing:interleaving} }}  -via_rule { {intersection: adjacent} {via_master: default}}

set_pg_strategy DEFAULT_mesh \
   -pattern {{name: mesh_pattern9} \
             {nets: VDD VSS}} -voltage_areas {DEFAULT_VA} \
   -blockage {{voltage_areas: uncore_sys IO_IF/pd_io SOC_CORE/uncore_synth/pd_uncore SOC_CORE/uncore_synth/uart_synth/pd_uart_gated SOC_CORE/uncore_synth/ahbapbbridge_synth/pd_bridge SOC_CORE/uncore_synth/spi_synth/pd_spi_gated core SOC_CORE/pd_soc_top}} \
   -extension {{nets: VDD VSS} {direction: B} {side: 4} {stop: outermost_ring}}
   
compile_pg -strategies DEFAULT_mesh
