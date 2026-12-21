class ahb_write_sequence extends uvm_sequence;
    `uvm_object_utils(ahb_write_sequence)

    bit fixed_data = 0;
    bit fixed_addr = 0;
    bit [9:0] addr;
    bit [31:0] data;

    function new(string name="ahb_write_sequence");
        super.new(name);
    endfunction

    virtual task body();
        ahb_transaction req;
        begin
            req = ahb_transaction::type_id::create("req");
            start_item(req);
            if(!req.randomize() with {xact_type==ahb_transaction::WRITE;
                                    if(local::fixed_addr)
                                        addr==local::addr;
                                    if(local::fixed_data)
                                        data==local::data;}) begin
                `uvm_fatal(get_type_name(),"Cannot randomize ahb_transaction");
            end
            finish_item(req);
        end
    endtask
endclass