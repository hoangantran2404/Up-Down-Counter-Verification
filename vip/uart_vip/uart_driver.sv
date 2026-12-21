class uart_driver extends uvm_driver #(uart_transaction);
    `uvm_component_utils(uart_driver)

    virtual uart_if vif;
    configuration cfg;

    function new(string name="uart_driver", uvm_component parent);
        super.new(name,parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual uart_if)::get(this,"","uart_vif",vif)) begin
            `uvm_error(get_type_name(),"Cannot get uart_vif from config_db");
        end
        if(!uvm_config_db#(configuration)::get(this,"","configuration",cfg)) begin
            `uvm_error(get_type_name(),"Cannot get configuration from config_db");
        end
    endfunction

    task uart_write(uart_transaction trans);
        realtime bit_time_ns;
        bit parity_bit;
        int unsigned data_width;
        int unsigned stop_count;
        bit_time_ns = cfg.get_bit_time_ns();
        begin
            //Start bit
            `uvm_info(get_type_name(),$sformatf("UART driver sends start bit at %0t",$time), UVM_LOW);
            if(trans.error_type == uart_transaction::START_BIT_ERROR) begin
                vif.uart_rxd = 0;
                #((bit_time_ns/4)*1ns);
            end else begin
                vif.uart_rxd = 0;
                #(bit_time_ns * 1ns);    
            end

            parity_bit = 0;
            
            //Data
            case(cfg.WLS)
                configuration::DATA_5_BIT: begin
                    data_width=5;
                end
                configuration::DATA_6_BIT: begin
                    data_width=6;
                end
                configuration::DATA_7_BIT: begin
                    data_width=7;
                end
                configuration::DATA_8_BIT: begin
                    data_width=8;
                end
            endcase

            for(int i=0;i<data_width;i++) begin
                vif.uart_rxd = trans.data[i];
                parity_bit ^= trans.data[i];
                `uvm_info(get_type_name(),$sformatf("At t=%0t, UART driver sends bit %0b to DUT",$time,trans.data[i]),UVM_LOW);
                #(bit_time_ns * 1ns);
            end

            //Parity
            if(cfg.PEN == configuration::ON) begin
                case(cfg.EPS)
                    configuration::EVEN: begin
                        parity_bit = parity_bit;
                    end
                    configuration::ODD: begin
                        parity_bit = ~parity_bit;
                    end
                    default:
                        `uvm_info(get_type_name(),"Unsupported parity mode", UVM_LOW)
                endcase
                if(trans.error_type==uart_transaction::PARITY_ERROR) begin
                    vif.uart_rxd = !parity_bit;
                end else begin
                    vif.uart_rxd = parity_bit;
                end
                `uvm_info(get_type_name(),$sformatf("UART driver sends parity bit %0b at %0t",vif.uart_rxd,$time), UVM_LOW);
                #(bit_time_ns * 1ns);
            end

            //Stop bit
            `uvm_info(get_type_name(),$sformatf("UART driver sends stop bit at %0t",$time), UVM_LOW);
            stop_count = (cfg.STB == configuration::STOP_2_BIT)? 2:1;
            repeat(stop_count) begin
                if(trans.error_type==uart_transaction::STOP_BIT_ERROR) begin
                    vif.uart_rxd = 0;
                end else begin
                    vif.uart_rxd = 1;
                end
                #(bit_time_ns * 1ns);
            end
            vif.uart_rxd = 1;
        end
    endtask

    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
        vif.uart_rxd = 1;
        while(1) begin
            seq_item_port.get_next_item(req);
            uart_write(req);
            seq_item_port.item_done();
        end
    endtask
endclass