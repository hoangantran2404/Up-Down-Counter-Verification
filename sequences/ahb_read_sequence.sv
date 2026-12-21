class ahb_read_sequence extends uvm_sequence;
    `uvm_object_utils(ahb_read_sequence)

    bit fixed_addr;
    bit [9:0] addr;

    function new(string name="ahb_read_sequence");
        super.new(name);
    endfunction

    virtual task body();
        ahb_transaction req;
        begin
            req = ahb_transaction::type_id::create("req");
            start_item(req);
            if(!req.randomize() with {xact_type==ahb_transaction::READ;
                                    if(local::fixed_addr)
                                        addr==local::addr;}) begin
                `uvm_fatal(get_type_name(),"Cannot randomize ahb_transaction");
            end
            finish_item(req);
        end
    endtask
endclass