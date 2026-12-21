class ahb_reg_block extends uvm_reg_block;
    `uvm_object_utils(ahb_reg_block)

    rand MDR_reg MDR;
    rand DLL_reg DLL;
    rand DLH_reg DLH;
    rand LCR_reg LCR;
    rand IER_reg IER;
    rand FSR_reg FSR;
    rand TBR_reg TBR;
    rand RBR_reg RBR;

    uvm_reg_map ahb_map;

    function new(string name="ahb_reg_block");
        super.new(name, UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        MDR = MDR_reg::type_id::create("MDR");
        MDR.configure(this);
        MDR.build();

        DLL = DLL_reg::type_id::create("DLL");
        DLL.configure(this);
        DLL.build();

        DLH = DLH_reg::type_id::create("DLH");
        DLH.configure(this);
        DLH.build();

        LCR = LCR_reg::type_id::create("LCR");
        LCR.configure(this);
        LCR.build();

        IER = IER_reg::type_id::create("IER");
        IER.configure(this);
        IER.build();

        FSR = FSR_reg::type_id::create("FSR");
        FSR.configure(this);
        FSR.build();

        TBR = TBR_reg::type_id::create("TBR");
        TBR.configure(this);
        TBR.build();

        RBR = RBR_reg::type_id::create("RBR");
        RBR.configure(this);
        RBR.build();

        ahb_map = create_map("ahb_map",'h0,4,UVM_LITTLE_ENDIAN);

        ahb_map.add_reg(MDR,`UVM_REG_ADDR_WIDTH'h00,"RW");
        ahb_map.add_reg(DLL,`UVM_REG_ADDR_WIDTH'h04,"RW");
        ahb_map.add_reg(DLH,`UVM_REG_ADDR_WIDTH'h08,"RW");
        ahb_map.add_reg(LCR,`UVM_REG_ADDR_WIDTH'h0c,"RW");
        ahb_map.add_reg(IER,`UVM_REG_ADDR_WIDTH'h10,"RW");
        ahb_map.add_reg(FSR,`UVM_REG_ADDR_WIDTH'h14,"RW");
        ahb_map.add_reg(TBR,`UVM_REG_ADDR_WIDTH'h18,"WO");
        ahb_map.add_reg(RBR,`UVM_REG_ADDR_WIDTH'h1c,"RO");

        lock_model();
    endfunction
endclass