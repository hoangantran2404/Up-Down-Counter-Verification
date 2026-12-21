class uart_transaction extends uvm_sequence_item;
    typedef enum bit[1:0] {UART_NO_ERROR=2'b00, START_BIT_ERROR=2'b01, PARITY_ERROR=2'b10, STOP_BIT_ERROR=2'b11} uart_error_e;

    rand bit [7:0] data;
    uart_error_e error_type;
    
    function new(string name="uart_transaction");
        super.new(name);
    endfunction

    `uvm_object_utils_begin(uart_transaction);
        `uvm_field_int(data,UVM_ALL_ON);
        `uvm_field_enum(uart_error_e, error_type, UVM_ALL_ON);
    `uvm_object_utils_end
endclass