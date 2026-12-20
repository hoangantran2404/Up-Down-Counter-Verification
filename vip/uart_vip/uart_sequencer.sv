class uart_sequencer extends uvm_sequencer #(uart_transaction);
    `uvm_component_utils(uart_sequencer);

    function new(string name="uart_sequencer", uvm_component parent)
        super.name(name, parent);
    endfunction
endclass