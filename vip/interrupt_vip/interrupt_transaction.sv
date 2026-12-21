class interrupt_transaction extends uvm_sequence_item;
    bit interrupt_signal;

    function new(string name="interrupt_transaction");
        super.new(name);
    endfunction

    `uvm_object_utils_begin(interrupt_transaction);
        `uvm_field_int(interrupt_signal, UVM_ALL_ON);
    `uvm_object_utils_end
endclass