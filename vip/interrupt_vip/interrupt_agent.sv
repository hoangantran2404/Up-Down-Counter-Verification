class interrupt_agent extends uvm_agent;
    `uvm_component_utils(interrupt_agent)

    virtual intr_if vif;
    interrupt_monitor monitor;

    function new(string name="interrupt_agent", uvm_component parent);
        super.new(name,parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual intr_if)::get(this,"","intr_if",vif)) begin
            `uvm_fatal(get_type_name(),"Cannot get intr_if from config_db");
        end
        monitor = interrupt_monitor::type_id::create("monitor",this);
        uvm_config_db#(virtual intr_if)::set(this,"monitor","intr_if",vif);
    endfunction
endclass