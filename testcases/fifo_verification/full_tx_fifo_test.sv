class full_tx_fifo_test extends base_test;
	`uvm_component_utils(full_tx_fifo_test)

	function new(string name="full_tx_fifo_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	virtual task run_scenario();
		//Set configuration
		if(!cfg.randomize() with {
					uart_frequency==100;
					BGE==configuration::ENABLE;
					PEN==configuration::OFF;	}) begin
			`uvm_fatal(get_type_name(), "Cannot randomize configuration");
		end
		cfg.divisor_generate();
		//TEST
		ahb_write_fixed_data(10'h000,{31'd0,cfg.OSM_SEL}); //MDR
		ahb_write_fixed_data(10'h004,{24'd0,cfg.divisor[7:0]}); // DLL
		ahb_write_fixed_data(10'h008,{24'd0,cfg.divisor[15:8]}); // DLH
		ahb_write_fixed_data(10'h010,{27'd0,5'b11111}); //IER
		ahb_write_fixed_data(10'h00c,{26'd0,cfg.BGE, cfg.EPS, cfg.PEN, cfg.STB, cfg.WLS}); //LCR
		ahb_read_data(10'h014);
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_write_random_data(10'h018); //TBR
		ahb_read_data(10'h014);
		#5ms;
	endtask
endclass	
