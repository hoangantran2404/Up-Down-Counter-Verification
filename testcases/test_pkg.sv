`ifndef TESTCASE_PKG_SV
`define TESTCASE_PKG_SV

package test_pkg;
	import uvm_pkg::*;
	import env_pkg::*;
	import uart_pkg::*;
	import seq_pkg::*;
	import config_pkg::*;
	import regmodel_pkg::*;
	
	`include"base_test.sv"

	//SIMPLEX_TX
	`include"simplex_tx/simplex_tx_start_bit_test.sv"
	`include"simplex_tx/simplex_tx_data_5_bit_test.sv"
	`include"simplex_tx/simplex_tx_data_6_bit_test.sv"
	`include"simplex_tx/simplex_tx_data_7_bit_test.sv"
	`include"simplex_tx/simplex_tx_data_8_bit_test.sv"
	`include"simplex_tx/simplex_tx_odd_5bit_test.sv"
	`include"simplex_tx/simplex_tx_odd_6bit_test.sv"
	`include"simplex_tx/simplex_tx_odd_7bit_test.sv"
	`include"simplex_tx/simplex_tx_odd_8bit_test.sv"
	`include"simplex_tx/simplex_tx_even_5bit_test.sv"
	`include"simplex_tx/simplex_tx_even_6bit_test.sv"
	`include"simplex_tx/simplex_tx_even_7bit_test.sv"
	`include"simplex_tx/simplex_tx_even_8bit_test.sv"
	`include"simplex_tx/simplex_tx_no_parity_bit_test.sv"
	`include"simplex_tx/simplex_tx_1_stop_bit_test.sv"
	`include"simplex_tx/simplex_tx_2_stop_bit_test.sv"

	//SIMPLEX_RX
	`include"simplex_rx/simplex_rx_start_bit_test.sv"
	`include"simplex_rx/simplex_rx_data_5_bit_test.sv"
	`include"simplex_rx/simplex_rx_data_6_bit_test.sv"
	`include"simplex_rx/simplex_rx_data_7_bit_test.sv"
	`include"simplex_rx/simplex_rx_data_8_bit_test.sv"
	`include"simplex_rx/simplex_rx_odd_5bit_test.sv"
	`include"simplex_rx/simplex_rx_odd_6bit_test.sv"
	`include"simplex_rx/simplex_rx_odd_7bit_test.sv"
	`include"simplex_rx/simplex_rx_odd_8bit_test.sv"
	`include"simplex_rx/simplex_rx_even_5bit_test.sv"
	`include"simplex_rx/simplex_rx_even_6bit_test.sv"
	`include"simplex_rx/simplex_rx_even_7bit_test.sv"
	`include"simplex_rx/simplex_rx_even_8bit_test.sv"
	`include"simplex_rx/simplex_rx_no_parity_bit_test.sv"
	`include"simplex_rx/simplex_rx_1_stop_bit_test.sv"
	`include"simplex_rx/simplex_rx_2_stop_bit_test.sv"

	//HALF_DUPLEX
	`include"half_duplex/half_duplex_start_bit_test.sv"
	`include"half_duplex/half_duplex_data_5_bit_test.sv"
	`include"half_duplex/half_duplex_data_6_bit_test.sv"
	`include"half_duplex/half_duplex_data_7_bit_test.sv"
	`include"half_duplex/half_duplex_data_8_bit_test.sv"
	`include"half_duplex/half_duplex_odd_5bit_test.sv"
	`include"half_duplex/half_duplex_odd_6bit_test.sv"
	`include"half_duplex/half_duplex_odd_7bit_test.sv"
	`include"half_duplex/half_duplex_odd_8bit_test.sv"
	`include"half_duplex/half_duplex_even_5bit_test.sv"
	`include"half_duplex/half_duplex_even_6bit_test.sv"
	`include"half_duplex/half_duplex_even_7bit_test.sv"
	`include"half_duplex/half_duplex_even_8bit_test.sv"
	`include"half_duplex/half_duplex_no_parity_bit_test.sv"
	`include"half_duplex/half_duplex_1_stop_bit_test.sv"
	`include"half_duplex/half_duplex_2_stop_bit_test.sv"

	//FULL_DUPLEX
	`include"full_duplex/full_duplex_start_bit_test.sv"
	`include"full_duplex/full_duplex_data_5_bit_test.sv"
	`include"full_duplex/full_duplex_data_6_bit_test.sv"
	`include"full_duplex/full_duplex_data_7_bit_test.sv"
	`include"full_duplex/full_duplex_data_8_bit_test.sv"
	`include"full_duplex/full_duplex_odd_5bit_test.sv"
	`include"full_duplex/full_duplex_odd_6bit_test.sv"
	`include"full_duplex/full_duplex_odd_7bit_test.sv"
	`include"full_duplex/full_duplex_odd_8bit_test.sv"
	`include"full_duplex/full_duplex_even_5bit_test.sv"
	`include"full_duplex/full_duplex_even_6bit_test.sv"
	`include"full_duplex/full_duplex_even_7bit_test.sv"
	`include"full_duplex/full_duplex_even_8bit_test.sv"
	`include"full_duplex/full_duplex_no_parity_bit_test.sv"
	`include"full_duplex/full_duplex_1_stop_bit_test.sv"
	`include"full_duplex/full_duplex_2_stop_bit_test.sv"

	//BAUDRATE
	`include"baudrate/baudrate_4800_osm_13_test.sv"
	`include"baudrate/baudrate_9600_osm_13_test.sv"
	`include"baudrate/baudrate_19200_osm_13_test.sv"
	`include"baudrate/baudrate_57600_osm_13_test.sv"
	`include"baudrate/baudrate_115200_osm_13_test.sv"
	`include"baudrate/baudrate_random_osm_13_test.sv"
	`include"baudrate/baudrate_4800_osm_16_test.sv"
	`include"baudrate/baudrate_9600_osm_16_test.sv"
	`include"baudrate/baudrate_19200_osm_16_test.sv"
	`include"baudrate/baudrate_57600_osm_16_test.sv"
	`include"baudrate/baudrate_115200_osm_16_test.sv"
	`include"baudrate/baudrate_random_osm_16_test.sv"

	//register_verification
	`include"register_verification/value_after_reset_test.sv"
	`include"register_verification/RW_register_test.sv"
	`include"register_verification/status_register_test.sv"
	`include"register_verification/W1C_register_test.sv"

	//error_verification
	`include"error_verification/start_bit_error_test.sv"
	`include"error_verification/even_parity_error_test.sv"
	`include"error_verification/odd_parity_error_test.sv"
	`include"error_verification/stop_bit_error_test.sv"

	//fifo_verification
	`include"fifo_verification/basic_rx_fifo_test.sv"
	`include"fifo_verification/full_rx_fifo_test.sv"
	`include"fifo_verification/basic_tx_fifo_test.sv"
	`include"fifo_verification/full_tx_fifo_test.sv"

endpackage: test_pkg
`endif
