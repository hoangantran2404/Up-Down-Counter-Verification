class MDR_reg extends uvm_reg;
    `uvm_object_utils(MDR_reg)

    uvm_reg_field rsvd;
    rand uvm_reg_field osm_sel;

    function new(string name="MDR_reg");
        super.new(name,32,UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        rsvd = uvm_reg_field::type_id::create("rsvd");
        osm_sel = uvm_reg_field::type_id::create("osm_sel");

        rsvd.configure(this,31,1,"RO",0,31'd0,1,0,1);
        osm_sel.configure(this,1,0,"RW",0,1'b0,1,1,1);         
    endfunction
endclass