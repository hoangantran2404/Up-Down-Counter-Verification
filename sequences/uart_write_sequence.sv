class uart_write_sequence extends uvm_sequence;
    `uvm_object_utils(uart_write_sequence)

    bit fixed_data;
    bit [7:0] data;
    uart_transaction::uart_error_e error_type;

    function new(string name="uart_write_sequence");
        super.new(name);
        error_type = uart_transaction::UART_NO_ERROR;
    endfunction

    virtual task body();
        uart_transaction req;
        begin
            req = uart_transaction::type_id::create("req");
            start_item(req);
            if(!req.randomize() with {if(local::fixed_data)
                                        data==local::data;}) begin
                `uvm_fatal(get_type_name(),"Cannot randomize uart_transaction");
            end
            finish_item(req);
        end
    endtask
endclass