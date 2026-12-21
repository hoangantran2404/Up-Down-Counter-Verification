class environment extends uvm_env;
    `uvm_component_utils(environment)
    
    virtual intr_if intr_vif;
    virtual ahb_if ahb_vif;
    virtual uart_if uart_vif;

    configuration cfg;

    ahb_agent ahb_agt;
    uart_agent uart_agt;
    interrupt_agent intr_agt;
    scoreboard sbd;

    ahb_adapter adapter;
    ahb_reg_block regmodel;
    uvm_reg_predictor#(ahb_transaction) ahb_predictor;

    function new(string name="environment", uvm_component parent);
        super.new(name,parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual intr_if)::get(this,"","intr_vif",intr_vif)) begin
            `uvm_fatal(get_type_name()," Cannot get intr_vif from config_db");
        end
        if(!uvm_config_db#(virtual ahb_if)::get(this,"","ahb_vif",ahb_vif)) begin
            `uvm_fatal(get_type_name()," Cannot get ahb_vif from config_db");
        end
        if(!uvm_config_db#(virtual uart_if)::get(this,"","uart_vif",uart_vif)) begin
            `uvm_fatal(get_type_name()," Cannot get uart_vif from config_db");
        end
        if(!uvm_config_db#(configuration)::get(this,"","configuration",cfg)) begin
            `uvm_fatal(get_type_name()," Cannot get configuration from config_db");
        end

        uvm_config_db#(virtual intr_if)::set(this,"intr_agt","intr_vif", intr_vif);
        uvm_config_db#(virtual ahb_if)::set(this,"ahb_agt","ahb_vif", ahb_vif);
        uvm_config_db#(virtual uart_if)::set(this,"uart_agt","uart_vif", uart_vif);
        uvm_config_db#(configuration)::set(this,"uart_agt","configuration", cfg);
        uvm_config_db#(configuration)::set(this,"sbd","configuration", cfg);

        ahb_agt = ahb_agent::type_id::create("ahb_agt", this);
        regmodel = ahb_reg_block::type_id::create("regmodel");
        regmodel.build();
        adapter = ahb_adapter::type_id::create("adapter");
        ahb_predictor = uvm_reg_predictor#(ahb_transaction)::type_id::create("ahb_predictor",this);
        uart_agt = uart_agent::type_id::create("uart_agt",this);
        intr_agt = interrupt_agent::type_id::create("intr_agt",this);
        sbd = scoreboard::type_id::create("sbd",this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        regmodel.ahb_map.set_sequencer(ahb_agt.sequencer,adapter);
        ahb_predictor.map = regmodel.ahb_map;
        ahb_predictor.adapter = adapter;
        ahb_agt.monitor.ahb_observed_port.connect(ahb_predictor.bus_in);
        ahb_agt.monitor.ahb_observed_port.connect(sbd.ahb_collected_port);
        uart_agt.monitor.uart_txd_observed_port.connect(sbd.uart_txd_collected_port);
        uart_agt.monitor.uart_rxd_observed_port.connect(sbd.uart_rxd_collected_port);
        intr_agt.monitor.intr_observed_port.connect(sbd.intr_collected_port);
    endfunction

endclass