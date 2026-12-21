class RBR_reg extends uvm_reg;
    `uvm_object_utils(RBR_reg)

    uvm_reg_field rsvd;
    rand uvm_reg_field rx_data;

    function new(string name="RBR_reg");
        super.new(name,32,UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        rsvd = uvm_reg_field::type_id::create("rsvd");
        rx_data = uvm_reg_field::type_id::create("rx_data");

        rsvd.configure(this,24,8,"RO",0,24'd0,1,0,1);
        rx_data.configure(this,8,0,"RO",1,8'd0,0,0,1);         
    endfunction
endclass