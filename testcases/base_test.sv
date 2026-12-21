class base_test extends uvm_test;
    `uvm_component_utils(base_test)

    environment env;

    virtual ahb_if ahb_vif;
    virtual uart_if uart_vif;
    virtual intr_if intr_vif;

    uvm_status_e status;

    configuration cfg;

    ahb_write_sequence ahb_write;
    ahb_read_sequence ahb_read;
    uart_write_sequence uart_write;

    function new(string name="base_test", uvm_component parent);
        super.new(name,parent);
        ahb_write = ahb_write_sequence::type_id::create("ahb_write");
        ahb_read = ahb_read_sequence::type_id::create("ahb_read");
        uart_write = uart_write_sequence::type_id::create("uart_write");
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual ahb_if)::get(this,"","ahb_vif",ahb_vif)) begin
            `uvm_fatal(get_type_name(), "Cannot get get ahb_if from config_db");
        end
        if(!uvm_config_db#(virtual uart_if)::get(this,"","uart_vif",uart_vif)) begin
            `uvm_fatal(get_type_name(), "Cannot get get uart_if from config_db");
        end
        if(!uvm_config_db#(virtual intr_if)::get(this,"","intr_vif",intr_vif)) begin
            `uvm_fatal(get_type_name(), "Cannot get get intr_if from config_db");
        end
        cfg = configuration::type_id::create("cfg");
        //Set VIF
        uvm_config_db#(virtual ahb_if)::set(this,"env","ahb_vif",ahb_vif);
        uvm_config_db#(virtual uart_if)::set(this,"env","uart_vif",uart_vif);
        uvm_config_db#(virtual intr_if)::set(this,"env","intr_vif",intr_vif);
        //Set cfg
        uvm_config_db#(configuration)::set(this,"env","configuration",cfg);
        env = environment::type_id::create("env",this);  
    endfunction

    task ahb_write_fixed_data(bit [9:0] addr, bit [31:0] data);
        ahb_write.fixed_data = 1;
        ahb_write.fixed_addr = 1;
        ahb_write.addr = addr;
        ahb_write.data = data;
        ahb_write.start(env.ahb_agt.sequencer);
    endtask

    task ahb_write_random_data(bit [9:0] addr);
        ahb_write.fixed_data = 0;
        ahb_write.fixed_addr = 1;
        ahb_write.addr = addr;
        ahb_write.start(env.ahb_agt.sequencer);
    endtask

    task ahb_read_data(bit [9:0] addr);
        ahb_read.fixed_addr = 1;
        ahb_read.addr = addr;
        ahb_read.start(env.ahb_agt.sequencer);
    endtask

    task uart_write_fixed_data(bit [7:0] data, uart_transaction::uart_error_e error_type = uart_transaction::UART_NO_ERROR);
        uart_write.error_type = error_type;
        uart_write.fixed_data = 1;
        uart_write.data = data;
        uart_write.start(env.uart_agt.sequencer);
    endtask

    task uart_write_random_data(uart_transaction::uart_error_e error_type = uart_transaction::UART_NO_ERROR);
        uart_write.error_type = error_type;
        uart_write.fixed_data = 0;
        uart_write.start(env.uart_agt.sequencer);
    endtask

    virtual task run_scenario();
    endtask

    virtual function void report_phase(uvm_phase phase);
        uvm_report_server server;
        int error_num;
        int fatal_num;

        super.report_phase(phase);
        server = uvm_report_server::get_server();

        error_num = server.get_severity_count(UVM_ERROR);
        fatal_num = server.get_severity_count(UVM_FATAL);

        if((error_num==0)&&(fatal_num==0)) begin
            `uvm_info("[Regression result]","TEST_PASSED", UVM_NONE);
        end else begin
            `uvm_info("[Regression result]","TEST FAILED", UVM_NONE);
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
        wait(ahb_vif.HRESETn==1);
        run_scenario();
        phase.drop_objection(this);
    endtask





endclass