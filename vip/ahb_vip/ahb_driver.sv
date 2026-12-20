class ahb_driver extends uvm_driver #(ahb_transaction);
    `uvm_component_utils(ahb_driver)

    virtual ahb_if vif;

    function new(string name="ahb_driver", uvm_component parent);
        super.new(name,parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual ahb_if)::get(this,"","ahb_if",vif)) begin
            `uvm_fatal(get_type_name(),"Cannot get ahb_if from config_db");
        end
    endfunction

    task ahb_write();
        ahb_transaction trans;
        begin
            @(posedge vif.HCLK);
            `uvm_info(get_type_name(), $sformatf("Write data = 32'h%0h to addr = 0x'%0h",req.data,req.addr), UVM_LOW);
            vif.HADDR= req.addr;
            vif.HBURST= req.burst_type;
            vif.HPROT= req.prot;
            vif.HSIZE= req.xfer_size;
            vif.HTRANS= 2'd2;
            vif.HWDATA= 32'd0;
            vif.HWRITE= 1'b1;
            @(posedge vif.HCLK);
            vif.HADDR = 0;
            vif.HBURST = 0;
            vif.HPROT = 0;
            vif.HSIZE = 0;
            vif.HTRANS= 0;
            vif.HWDATA= req.data;
            vif.HWRITE= 1'b0;
            do begin
                @(posedge vif.HCLK);
            end while(!vif.HREADYOUT);
            req.hresp = vif.HRESP;
            vif.HWDATA = 32'd0; 
        end
    endtask

    task ahb_read();
        ahb_transaction trans;
        begin
            @(posedge vif.HCLK);
            vif.HADDR = req.addr;
            vif.HBURST = req.burst_type;
            vif.HPROT = req.prot;
            vif.HSIZE =req.xfer_size;
            vif.HTRANS = 2'd2;
            vif.HWDATA = 32'd0;
            vif.HWRITE = 1'b0;
            @(posedge vif.HCLK);
            vif.HADDR = 0;
            vif.HBURST = 0;
            vif.HPROT = 0;
            vif.HSIZE = 0;
            vif.HTRANS = 0;
            vif.HWRITE = 1'b0;
            do begin
                @(posedge vif.HCLK);
            end while(!vif.HREADYOUT);
            @(negedge vif.HCLK);
            req.data = vif.HRDATA;
            req.hresp = vif.HRESP;
            `uvm_info(get_type_name(),$sformatf("Read data = 32'h%0h from addr = 0x'%0h",req.data,req.addr),UVM_LOW);
        end
    endtask

    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
        vif.HMASTLOCK = 0;
        vif.HSEL = 1;
        while(1) begin
            seq_item_port.get_next_item(req);
            if(req.xact_type==ahb_transaction::WRITE) begin
                ahb_write();
            end else begin
                ahb_read();
            end
            seq_item_export.item_done();
        end
    endtask
endclass