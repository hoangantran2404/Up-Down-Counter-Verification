`ifndef REGMODEL_PKG_SV
`define REGMODEL_PKG_SV
package regmodel_pkg;
    import uvm_pkg::*;
    import ahb_pkg::*;

    `include "register/DLH_reg.sv"
    `include "register/DLL_reg.sv"
    `include "register/FSR_reg.sv"
    `include "register/IER_reg.sv"
    `include "register/LCR_reg.sv"
    `include "register/MDR_reg.sv"
    `include "register/RBR_reg.sv"
    `include "register/TBR_reg.sv"

    `include "ahb_adapter.sv"
    `include "ahb_reg_block.sv"
endpackage
`endif