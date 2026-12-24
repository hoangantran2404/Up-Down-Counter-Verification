class RW_register_test extends base_test;
	`uvm_component_utils(RW_register_test)

	function new(string name="RW_register_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	virtual task run_scenario();
		if(!cfg.randomize() with {
					uart_frequency==100;
					BGE==configuration::ENABLE;} )begin
			`uvm_fatal(get_type_name(),"Cannot randomize configuration");
		end
		cfg.divisor_generate();
		//TEST
		env.regmodel.MDR.write(status,{31'd0,cfg.OSM_SEL});
		env.regmodel.DLL.write(status,{24'd0,cfg.divisor[7:0]});
		env.regmodel.DLH.write(status,{24'd0,cfg.divisor[15:8]});
		env.regmodel.LCR.write(status,{26'd0,cfg.BGE,cfg.EPS,cfg.PEN,cfg.STB,cfg.WLS});
		env.regmodel.IER.write(status,{27'd0,5'b11111});
		
		env.regmodel.MDR.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		env.regmodel.DLL.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		env.regmodel.DLH.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		env.regmodel.LCR.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		env.regmodel.IER.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		#5ms;
	endtask
endclass	
