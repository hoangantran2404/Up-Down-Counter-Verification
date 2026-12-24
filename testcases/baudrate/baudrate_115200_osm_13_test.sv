class baudrate_115200_osm_13_test extends base_test;
	`uvm_component_utils(baudrate_115200_osm_13_test)

	function new(string name="baudrate_115200_osm_13_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	virtual task run_scenario();
		//Set configuration
		if(!cfg.randomize() with {
					uart_frequency==100;
					desired_baudrate==115200;
					BGE==configuration::ENABLE;
					PEN==configuration::OFF;
					OSM_SEL==configuration::MODE_13; }) begin
			`uvm_fatal(get_type_name(), "Cannot randomize configuration");
		end
		cfg.divisor_generate();
		//TEST
		ahb_write_fixed_data(10'h000,{31'd0,cfg.OSM_SEL}); //MDR
		ahb_write_fixed_data(10'h004,{24'd0,cfg.divisor[7:0]}); // DLL
		ahb_write_fixed_data(10'h008,{24'd0,cfg.divisor[15:8]}); // DLH
		ahb_write_fixed_data(10'h010,{27'd0,5'b11111}); //IER
		ahb_write_fixed_data(10'h00c,{26'd0,cfg.BGE, cfg.EPS, cfg.PEN, cfg.STB, cfg.WLS}); //LCR
		ahb_write_random_data(10'h018); //TBR
		#5ms;
	endtask
endclass	
