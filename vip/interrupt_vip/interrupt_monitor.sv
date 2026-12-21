class interrupt_monitor extends uvm_monitor;
    `uvm_component_utils(interrupt_monitor)

    uvm_analysis_port#(interrupt_transaction) intr_observed_port;
    virtual intr_if vif;

    function new(string name="interrupt_monitor", uvm_component parent);
        super.new(name, parent);
        intr_observed_port = new("intr_observed_port",this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual intr_if)::get(this,"","intr_if", vif)) begin
            `uvm_fatal(get_type_name(),"Cannot get intr_if from config_db");
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        interrupt_transaction trans;
        super.run_phase(phase);
        while(1) begin
            @(vif.interrupt);
            trans = interrupt_transaction::type_id::create("trans");
            trans.interrupt_signal = vif.interrupt;
            intr_observed_port.write(trans);
        end
    endtask
endclass