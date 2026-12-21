class DLL_reg extends uvm_reg;
    `uvm_object_utils(DLL_reg)

    uvm_reg_field rsvd;
    rand uvm_reg_field dll;

    function new(string name="DLL_reg");
        super.new(name,32,UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        rsvd = uvm_reg_field::type_id::create("rsvd");
        dll = uvm_reg_field::type_id::create("dll");

        rsvd.configure(this,24,8,"RO",0,24'd0,1,0,1);
        dll.configure(this,8,0,"RW",0,8'd0,1,1,1);
    endfunction
endclass