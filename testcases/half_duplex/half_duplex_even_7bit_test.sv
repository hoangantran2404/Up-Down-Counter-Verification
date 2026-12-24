class half_duplex_even_7bit_test extends base_test;
	`uvm_component_utils(half_duplex_even_7bit_test)

	function new(string name="half_duplex_even_7bit_test",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	virtual task run_scenario();
		//Set configuration
		if(!cfg.randomize() with {
					uart_frequency==100;
					BGE==configuration::ENABLE;
					WLS==configuration::DATA_7_BIT;
					PEN==configuration::ON;
			       		EPS==configuration::EVEN;	}) begin
			`uvm_fatal(get_type_name(), "Cannot randomize configuration");
		end
		cfg.divisor_generate();
		//TEST
		//1. Send data from UART to AHB
		ahb_write_fixed_data(10'h000,{31'd0,cfg.OSM_SEL}); //MDR
		ahb_write_fixed_data(10'h004,{24'd0,cfg.divisor[7:0]}); // DLL
		ahb_write_fixed_data(10'h008,{24'd0,cfg.divisor[15:8]}); // DLH
		ahb_write_fixed_data(10'h010,{27'd0,5'b11111}); //IER
		ahb_write_fixed_data(10'h00c,{26'd0,cfg.BGE, cfg.EPS, cfg.PEN, cfg.STB, cfg.WLS}); //LCR
		uart_write_fixed_data(8'b01110011); 
		ahb_read_data(10'h01c);

		//2. Send data from AHB to UART
		ahb_write_fixed_data(10'h000,{31'd0,cfg.OSM_SEL}); //MDR
		ahb_write_fixed_data(10'h004,{24'd0,cfg.divisor[7:0]}); // DLL
		ahb_write_fixed_data(10'h008,{24'd0,cfg.divisor[15:8]}); // DLH
		ahb_write_fixed_data(10'h010,{27'd0,5'b11111}); //IER
		ahb_write_fixed_data(10'h00c,{26'd0,cfg.BGE, cfg.EPS, cfg.PEN, cfg.STB, cfg.WLS}); //LCR
		ahb_write_fixed_data(10'h018,{24'd0,8'b01100111}); 

		#5ms;
	endtask
endclass	
