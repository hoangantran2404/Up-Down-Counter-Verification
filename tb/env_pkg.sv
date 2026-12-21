`ifndef ENV_PKG
`define ENV_PKG
package env_pkg;
    timeunit 1ns;
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import config_pkg::*;
    import uart_pkg::*;
    import ahb_pkg::*;
    import intr_pkg::*;
    import regmodel_pkg::*;

    `include "scoreboard.sv"
    `include "environment.sv"
endpackage
`endif 