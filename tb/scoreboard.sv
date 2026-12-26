`uvm_analysis_imp_decl(_ahb);
`uvm_analysis_imp_decl(_uart_txd);
`uvm_analysis_imp_decl(_uart_rxd);
`uvm_analysis_imp_decl(_intr);

class scoreboard extends uvm_scoreboard;
    `uvm_component_utils(scoreboard)

    uvm_analysis_imp_ahb#(ahb_transaction,scoreboard) ahb_collected_port;
    uvm_analysis_imp_uart_txd#(uart_transaction,scoreboard) uart_txd_collected_port;
    uvm_analysis_imp_uart_rxd#(uart_transaction,scoreboard) uart_rxd_collected_port;
    uvm_analysis_imp_intr#(interrupt_transaction,scoreboard) intr_collected_port;

    ahb_transaction ahb_tbr_q[$];
    ahb_transaction ahb_rbr_q[$];
    uart_transaction uart_txd_q[$];
    uart_transaction uart_rxd_q[$];

    configuration cfg;

    covergroup uart_frame_cg;
        cp_wls: coverpoint cfg.WLS{
            bins data_5bit = {configuration::DATA_5_BIT};
            bins data_6bit = {configuration::DATA_6_BIT};
            bins data_7bit = {configuration::DATA_7_BIT};
            bins data_8bit = {configuration::DATA_8_BIT};
        }
        cp_stb: coverpoint cfg.STB{
            bins stop_1bit = {configuration::STOP_1_BIT};
            bins stop_2bit = {configuration::STOP_2_BIT};
        }
        cp_parity: coverpoint {cfg.PEN,cfg.EPS}{
            bins no_parity = {2'b00, 2'b01};
            bins odd_parity = {2'b10};
            bins even_parity = {2'b11};
        }
        cp_osm: coverpoint cfg.OSM_SEL{
            bins mode_16 = {configuration::MODE_16};
            bins mode_13 = {configuration::MODE_13};
        }
        cp_baudrate: coverpoint cfg.BAUDRATE{
            bins baud_2400 = {2400};
            bins baud_4800 = {4800};
            bins baud_9600 = {9600};
            bins baud_19200= {19200};
            bins baud_38400= {38400};
            bins baud_76800= {76800};   
            bins baud_112500= {115200};
        }

        uart_frame_corss:
            cross cp_wls, cp_parity, cp_stb;
        baudrate_cross:
            cross cp_osm, cp_baudrate;
    endgroup

    function new(string name="scoreboard", uvm_component parent);
        super.new(name, parent);
        ahb_collected_port = new("ahb_collected_port",this);
        uart_txd_collected_port = new("uart_txd_collected_port",this);
        uart_rxd_collected_port = new("uart_rxd_collected_port",this);
        intr_collected_port = new("intr_collected_port",this);
        uart_frame_cg = new();
    endfunction

    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
    endtask

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(configuration)::get(this,"","configuration", cfg)) begin
            `uvm_fatal(get_type_name(),"Cannot get configuration from config_db");
        end
    endfunction

    function void compare_data(input bit [7:0] ahb_data, input bit [7:0] uart_data, output bit matched, output int unsigned data_length);
        case(cfg.WLS)
            configuration::DATA_5_BIT: begin
                matched = (ahb_data[4:0]==uart_data[4:0]);
                data_length = 5;
            end
            configuration::DATA_6_BIT: begin
                matched = (ahb_data[5:0]==uart_data[5:0]);
                data_length = 6;
            end
            configuration::DATA_7_BIT: begin
                matched = (ahb_data[6:0]==uart_data[6:0]);
                data_length = 7;
            end
            configuration::DATA_8_BIT: begin
                matched = (ahb_data[7:0]==uart_data[7:0]);
                data_length = 8;
            end
            default: begin
                matched = (ahb_data[7:0]==uart_data[7:0]);
                data_length = 8;
            end
        endcase
    endfunction

    function void compare_ahb_to_uart_txd();
        bit matched;
        int unsigned data_length;
        ahb_transaction ahb_trans;
        uart_transaction uart_trans;
        while((ahb_tbr_q.size()>0)&&(uart_txd_q.size()>0)) begin
            ahb_trans = ahb_tbr_q.pop_front();
            uart_trans = uart_txd_q.pop_front();
            compare_data(ahb_trans.data[7:0],uart_trans.data[7:0], matched, data_length);

            if(matched) begin
                `uvm_info(get_type_name(),$sformatf("[AHB_TO_UART_TXD] Data is MATCHED(%0d'h%0h)",data_length, uart_trans.data), UVM_LOW);
            end else begin
                `uvm_error(get_type_name(),$sformatf("[AHB_TO_UART_TXD] Data is NOT MATCHED(%0d'h%0h)",data_length, uart_trans.data));
            end
        end
    endfunction

    function void compare_uart_rxd_to_ahb();
        bit matched;
        int unsigned data_length;
        ahb_transaction ahb_trans;
        uart_transaction uart_trans;
        while((ahb_rbr_q.size()>0)&&(uart_rxd_q.size()>0)) begin
            ahb_trans = ahb_rbr_q.pop_front();
            uart_trans = uart_rxd_q.pop_front();
            compare_data(ahb_trans.data[7:0],uart_trans.data[7:0], matched, data_length);

            if(matched) begin
                `uvm_info(get_type_name(),$sformatf("[UART_RXD_TO_AHB] Data is MATCHED(%0d'h%0h)",data_length, uart_trans.data), UVM_LOW);
            end else begin
                `uvm_error(get_type_name(),$sformatf("[UART_RXD_TO_AHB] Data is NOT MATCHED(%0d'h%0h)",data_length, uart_trans.data));
            end
        end
    endfunction

    virtual function void write_ahb(ahb_transaction trans);
        ahb_transaction received_trans;
        begin
                `uvm_info(get_type_name(),"Get data from AHB monitor", UVM_LOW);
                trans.print();
                $cast(received_trans, trans.clone());
                if((received_trans.xact_type==ahb_transaction::WRITE)&&(received_trans.addr==10'h018)) begin
                    ahb_tbr_q.push_back(received_trans);
                    compare_ahb_to_uart_txd();
                end else if((received_trans.xact_type==ahb_transaction::READ)&&(received_trans.addr==10'h01c)) begin
                    ahb_rbr_q.push_back(received_trans);
                    compare_uart_rxd_to_ahb();
                end else if((received_trans.xact_type==ahb_transaction::READ)&&(received_trans.addr==10'h010)) begin
                    `uvm_info(get_type_name(),$sformatf("[IER READ] IER = 0x%08h(parity_error_en=%0b, rx_empty_en=%0b,
                    rx_full_en=%0b, tx_empty_en=%0b, tx_full_en=%0b)",received_trans.data,received_trans.data[4],
                    received_trans.data[3],received_trans.data[2],received_trans.data[1],received_trans.data[0]), UVM_LOW);
                end else if((received_trans.xact_type==ahb_transaction::READ)&&(received_trans.addr==10'h014)) begin
                    `uvm_info(get_type_name(),$sformatf("[FSR READ] FSR = 0x%08h(parity_error_en=%0b, rx_empty=%0b,
                    rx_full=%0b, tx_empty=%0b, tx_full=%0b)",received_trans.data,received_trans.data[4],
                    received_trans.data[3],received_trans.data[2],received_trans.data[1],received_trans.data[0]), UVM_LOW);
                end
        end
    endfunction

    virtual function void write_uart_txd(uart_transaction trans);
        uart_transaction received_trans;
        begin
            `uvm_info(get_type_name(),"Get data from UART_txd monitor", UVM_LOW);
            trans.print();
            $cast(received_trans, trans.clone());
            uart_txd_q.push_back(received_trans);
            uart_frame_cg.sample();
            compare_ahb_to_uart_txd();
        end
    endfunction

    virtual function void write_uart_rxd(uart_transaction trans);
        uart_transaction received_trans;
        begin
            `uvm_info(get_type_name(),"Get data from UART_rxd monitor", UVM_LOW);
            trans.print();
            $cast(received_trans, trans.clone());
            uart_rxd_q.push_back(received_trans);
            uart_frame_cg.sample();
            compare_uart_rxd_to_ahb();
        end
    endfunction

    virtual function void write_intr(interrupt_transaction trans);
        begin
            `uvm_info(get_type_name(), $sformatf("Interrupt is %0d from INTERRUPT monitor",trans.interrupt_signal), UVM_LOW);
        end
    endfunction
endclass
