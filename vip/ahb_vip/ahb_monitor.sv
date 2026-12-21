class ahb_monitor extends uvm_monitor;
    `uvm_component_utils(ahb_monitor)

    virtual ahb_if vif;
    uvm_analysis_port#(ahb_transaction) ahb_observed_port;

    function new(string name="ahb_monitor", uvm_component parent);
        super.new(name,parent);
        ahb_observed_port = new("ahb_observed_port",this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual ahb_if)::get(this,"","ahb_if",vif)) begin
            `uvm_fatal(get_type_name(), "Cannot get ahb_if from config_db");
        end
    endfunction

    task observe_data();
        ahb_transaction trans;
        while(1) begin
            @(negedge vif.HCLK);
            if(vif.HSEL && (vif.HTRANS==2'b10)) begin
                trans = ahb_transaction::type_id::create("trans");
                trans.addr = vif.HADDR;
                trans.xact_type = vif.HWRITE? ahb_transaction::WRITE : ahb_transaction::READ;
                trans.xfer_size = ahb_transaction::xfer_size_enum'(vif.HSIZE);
                trans.burst_type = ahb_transaction::burst_type_enum'(vif.HBURST);
                trans.prot = vif.HPROT;
                trans.lock = vif.HMASTLOCK;

                do begin
                    @(negedge vif.HCLK);
                end while(!vif.HREADYOUT);

                trans.data = (trans.xact_type==ahb_transaction::WRITE)? vif.HWDATA : vif.HRDATA;
                trans.hresp = vif.HRESP;
                ahb_observed_port.write(trans);
            end
        end
    endtask

    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
        fork
            observe_data();
        join
    endtask

endclass