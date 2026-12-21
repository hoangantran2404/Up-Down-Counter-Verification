class ahb_adapter extends uvm_reg_adapter;
    `uvm_object_utils(ahb_adapter)

    function new(string name="ahb_adapter");
        super.new(name);
        supports_byte_enable = 0;
        provides_responses = 0;
    endfunction

    virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
        ahb_transaction trans = ahb_transaction::type_id::create("trans");
        trans.xact_type = (rw.kind==UVM_WRITE)? ahb_transaction::WRITE : ahb_transaction::READ;
        trans.addr = rw.addr;
        trans.data = rw.data;
        trans.xfer_size = ahb_transaction::SIZE_32BIT;
        trans.burst_type = ahb_transaction::SINGLE;
        trans.prot = 4'd0;
        trans.lock= 1'b0;
        `uvm_info(get_type_name(),$sformatf("reg2bus: address=0x%0h, data=32'h%0h",trans.addr,trans.data),UVM_LOW);
        return trans;
    endfunction

    virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
        ahb_transaction trans;
        if(!$cast(trans,bus_item)) begin
            `uvm_fatal(get_type_name(),"bus2reg: Cannot cast bus to reg");
        end
        rw.kind = (trans.xact_type==ahb_transaction::WRITE)? UVM_WRITE: UVM_READ;
        rw.addr = trans.addr;
        rw.data = trans.data;
        rw.status = trans.hresp? UVM_NOT_OK : UVM_IS_OK;
    endfunction
endclass