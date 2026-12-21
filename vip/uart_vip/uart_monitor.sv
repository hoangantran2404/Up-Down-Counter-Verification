class uart_monitor extends uvm_monitor;
    `uvm_component_utils(uart_monitor);

    virtual uart_if vif;
    configuration cfg;
    uvm_analysis_port #(uart_transaction) uart_txd_observed_port;
    uvm_analysis_port #(uart_transaction) uart_rxd_observed_port;

    function new(string name="uart_monitor", uvm_component parent);
        super.new(name, parent);
        uart_txd_observed_port = new("uart_txd_observed_port",this);
        uart_rxd_observed_port = new("uart_rxd_observed_port",this);
    endfunction

    function int unsigned get_data_width();
        case(cfg.WLS)
            configuration::DATA_5_BIT: begin
                return 5;
            end
            configuration::DATA_6_BIT: begin
                return 6;
            end
            configuration::DATA_7_BIT: begin
                return 7;
            end
            configuration::DATA_8_BIT: begin
                return 8;
            end
            default: return 8;
        endcase
    endfunction

    function int unsigned get_stop_bit();
        case(cfg.STB)
            configuration::STOP_1_BIT: begin
                return 1;
            end
            configuration::STOP_2_BIT: begin
                return 2;
            end
            default: return 1;
        endcase
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual uart_if)::get(this,"","uart_vif",vif)) begin
            `uvm_fatal(get_type_name(),"Cannot get uart_vif from config_db");
        end
        if(!uvm_config_db#(configuration)::get(this,"","configuration",cfg)) begin
            `uvm_fatal(get_type_name(),"Cannot get configuration from config_db");
        end
    endfunction

    task observe_txd();
        realtime bit_time_ns;
        int unsigned data_width;
        int unsigned stop_bit;
        uart_transaction tx_trans;
        bit expected_parity;
        bit received_parity;
        while(1) begin
            stop_bit = get_stop_bit();
            tx_trans = uart_transaction::type_id::create("tx_trans");

            @(negedge vif.uart_txd);
            `uvm_info(get_type_name(),$sformatf("UART TXD start detected at %0t",$time),UVM_LOW);
            bit_time_ns = cfg.get_bit_time_ns();
            data_width = get_data_width();
            #((bit_time_ns/2)*1ns);
            //Start bit
            if(vif.uart_txd!=0) begin
                `uvm_error(get_type_name(),"Start bit is error");
            end
            //Data
            expected_parity = 0;
            for(int i=0; i<data_width;i++) begin
                #(bit_time_ns * 1ns);
                tx_trans.data[i] = vif.uart_txd;
                expected_parity ^=vif.uart_txd;
                `uvm_info(get_type_name(), $sformatf("At t=%0t, data received is %0b",$time, vif.uart_txd), UVM_LOW);
            end
            //Parity bit
            if(cfg.PEN == configuration::ON) begin
                #(bit_time_ns * 1ns);
                received_parity = vif.uart_txd;
                case(cfg.EPS)
                    configuration::EVEN:begin
                        if(received_parity != expected_parity) begin
                            `uvm_error(get_type_name(),$sformatf("Parity error: EVEN parity, data=%0h, expected=%0b, receivede=%0b",tx_trans.data,expected_parity,received_parity))
                        end else begin
                            `uvm_info(get_type_name(),$sformatf("Get parity bit %0b", received_parity), UVM_LOW);
                        end
                    end
                    configuration::ODD:begin
                        if(received_parity != ~expected_parity) begin
                            `uvm_error(get_type_name(),$sformatf("Parity error: ODD parity, data=%0h, expected=%0b, receivede=%0b",tx_trans.data,expected_parity,received_parity))
                        end else begin
                            `uvm_info(get_type_name(),$sformatf("Get parity bit %0b", received_parity), UVM_LOW);
                        end
                    end
                endcase
            end
            //Stop bit
            repeat(stop_bit) begin
                #(bit_time_ns * 1ns);
                if(vif.uart_txd!=1) begin
                    `uvm_error(get_type_name(),"Stop bit is error");
                end
            end
            `uvm_info(get_type_name(),$sformatf("Observed UART TXD frame: data=0x%0h, WLS=%0d, PEN=%0d, STB=%0d, BAUD=%0d",tx_trans.data,cfg.WLS,cfg.PEN,cfg.STB,cfg.desired_baudrate), UVM_LOW);
            uart_txd_observed_port.write(tx_trans);
        end
    endtask

    task observe_rxd();
        realtime bit_time_ns;
        int unsigned data_width;
        int unsigned stop_bit;
        uart_transaction rx_trans;
        bit expected_parity;
        bit received_parity;
        while(1) begin
            stop_bit = get_stop_bit();
            rx_trans = uart_transaction::type_id::create("rx_trans");

            @(negedge vif.uart_rxd);
            `uvm_info(get_type_name(),$sformatf("UART TXD start detected at %0t",$time),UVM_LOW);
            bit_time_ns = cfg.get_bit_time_ns();
            data_width = get_data_width();
            #((bit_time_ns/2)*1ns);
            //Start bit
            if(vif.uart_rxd!=0) begin
                `uvm_error(get_type_name(),"Start bit is error");
            end
            //Data
            expected_parity = 0;
            for(int i=0; i<data_width;i++) begin
                #(bit_time_ns * 1ns);
                rx_trans.data[i] = vif.uart_rxd;
                expected_parity ^=vif.uart_rxd;
                `uvm_info(get_type_name(), $sformatf("At t=%0t, data received is %0b",$time, vif.uart_rxd), UVM_LOW);
            end
            //Parity bit
            if(cfg.PEN == configuration::ON) begin
                #(bit_time_ns * 1ns);
                received_parity = vif.uart_rxd;
                case(cfg.EPS)
                    configuration::EVEN:begin
                        if(received_parity != expected_parity) begin
                            `uvm_error(get_type_name(),$sformatf("Parity error: EVEN parity, data=%0h, expected=%0b, receivede=%0b",rx_trans.data,expected_parity,received_parity))
                        end else begin
                            `uvm_info(get_type_name(),$sformatf("Get parity bit %0b", received_parity), UVM_LOW);
                        end
                    end
                    configuration::ODD:begin
                        if(received_parity != ~expected_parity) begin
                            `uvm_error(get_type_name(),$sformatf("Parity error: ODD parity, data=%0h, expected=%0b, receivede=%0b",rx_trans.data,expected_parity,received_parity))
                        end else begin
                            `uvm_info(get_type_name(),$sformatf("Get parity bit %0b", received_parity), UVM_LOW);
                        end
                    end
                endcase
            end
            //Stop bit
            repeat(stop_bit) begin
                #(bit_time_ns * 1ns);
                if(vif.uart_rxd!=1) begin
                    `uvm_error(get_type_name(),"Stop bit is error");
                end
            end
            `uvm_info(get_type_name(),$sformatf("Observed UART TXD frame: data=0x%0h, WLS=%0d, PEN=%0d, STB=%0d, BAUD=%0d",rx_trans.data,cfg.WLS,cfg.PEN,cfg.STB,cfg.desired_baudrate), UVM_LOW);
            uart_rxd_observed_port.write(rx_trans);
        end
    endtask

    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
        fork
            observe_txd();
            observe_rxd();
        join
    endtask
endclass