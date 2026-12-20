class ahb_agent extends uvm_agent;
    `uvm_component_utils(ahb_agent)

    virtual ahb_if vif;

    ahb_driver driver;
    ahb_sequencer sequencer;
    ahb_monitor monitor;

    function new(string name="ahb_agent", uvm_component parent);
        super.new(name,parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual ahb_if)::get(this,"","ahb_vif",vif))begin
            `uvm_fatal(get_type_name(),"Cannot get virtual interface from config_db");
        end
        if(get_is_active() == UVM_ACTIVE) begin
            sequencer = ahb_sequencer::type_id::create("sequencer",this);
            driver = ahb_driver::type_id::create("driver", this);
            uvm_config_db#(virtual ahb_if)::set(this,"driver","ahb_if",vif);
        end
        monitor = ahb_monitor::type_id::create("monitor",this);
        uvm_config_db#(virtual ahb_if)::set(this,"monitor","ahb_if",vif);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if(get_is_active()==UVM_ACTIVE) begin
            driver.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction
endclass