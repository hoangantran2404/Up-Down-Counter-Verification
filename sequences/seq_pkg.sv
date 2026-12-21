`ifndef SEQ_PKG
`define SEQ_PKG
package seq_pkg;
    import uvm_pkg::*;
    import uart_pkg::*;
    import ahb_pkg::*;

    `include "ahb_write_sequence.sv"
    `include "ahb_read_sequence.sv"
    `include "uart_write_sequence.sv"
endpackage
`endif