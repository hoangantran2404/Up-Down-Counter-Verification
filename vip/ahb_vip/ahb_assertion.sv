module ahb_assertion(ahb_if vif);
    sequence hreadyout_sequence;
        !vif.HREADYOUT ##1 !vif.HREADYOUT ##1 vif.HREADYOUT;
    endsequence

    property hreadyout_check;
        @(posedge vif.HCLK)
        disable iff (!vif.HRESETn)
        (vif.HSEL && vif.HREADYOUT && vif.HADDR inside {10'h00,10'h04,10'h08,10'h0c,10'h10, 10'h14,10'h18,10'h1c} 
                                                        && ((vif.HTRANS==2'b10)|(vif.HTRANS==2'b11))) |=> hreadyout_sequence;
    endproperty

    hreadyout_assert: assert property(hreadyout_check)
    else begin
        `uvm_error("[ahb_assertion]","Hreadyout is error");
    end

    cover_write: cover property(
        @(posedge vif.HCLK)
        disable iff(!vif.HRESETn)
        vif.HSEL && vif.HTRANS == 2'b10 &&
        vif.HREADYOUT && vif.HWRITE &&
        vif.HADDR inside {10'h00,10'h04,10'h08,10'h0c,10'h10, 10'h14,10'h18,10'h1c}
    );

    cover_read: cover property(
        @(posedge vif.HCLK)
        disable iff(!vif.HRESETn)
        vif.HSEL && vif.HTRANS == 2'b10 &&
        vif.HREADYOUT && !vif.HWRITE &&
        vif.HADDR inside {10'h00,10'h04,10'h08,10'h0c,10'h10, 10'h14,10'h18,10'h1c}
    );
endmodule
