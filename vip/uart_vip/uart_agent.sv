class uart_agent extends uvm_agent;
    `uvm_component_utils(uart_agent)

    virtual uart_if vif;
    configuration cfg;

    uart_driver driver;
    uart_monitor monitor;
    uart_sequencer sequencer;

    function new(string name="uart_agent", uvm_component parent);
        super.new(name,parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual uart_if)::get(this,"","uart_vif",vif)) begin
            `uvm_fatal(get_type_name(),"Cannot get uart_vif from config_db");
        end 
        if(!uvm_config_db#(configuration)::get(this,"","configuration",cfg)) begin
            `uvm_fatal(get_type_name(),"Cannot get configuration from config_db");
        end 

        if(get_is_active() == UVM_ACTIVE)begin
            `uvm_info(get_type_name(),"UART agent is built with UVM_ACTIVE", UVM_LOW);
            sequencer = uart_sequencer::type_id::create("sequencer",this);
            driver = uart_driver::type_id::create("driver",this);
            uvm_config_db#(virtual uart_if)::set(this,"driver","uart_vif",vif);
            uvm_config_db#(configuration)::set(this,"driver","configuration",cfg);
        end
        monitor = uart_monitor::type_id::create("monitor", this);
        uvm_config_db#(virtual uart_if)::set(this,"monitor","uart_vif",vif);
        uvm_config_db#(configuration)::set(this,"monitor","configuration",cfg);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if(get_is_active()==UVM_ACTIVE) begin
            driver.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction
endclass