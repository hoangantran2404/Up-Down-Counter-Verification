class value_after_reset_test extends base_test;
	`uvm_component_utils(value_after_reset_test)

	function new(string name="value_after_reset_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	virtual task run_scenario();
		//TEST
		env.regmodel.reset();

		env.regmodel.MDR.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		env.regmodel.DLL.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		env.regmodel.DLH.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		env.regmodel.LCR.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		env.regmodel.IER.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		env.regmodel.FSR.mirror(status,UVM_CHECK, UVM_FRONTDOOR);
		#5ms;
	endtask
endclass	
