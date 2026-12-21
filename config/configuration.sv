class configuration extends uvm_object;
    `uvm_object_utils(configuration)

    typedef enum bit {MODE_13=1'b1, MODE_16=1'b0} OSM_SEL_e;
    typedef enum bit {ENABLE=1, DISABLE=0} BGE_e;
    typedef enum bit {OFF=0, ON=1} PEN_e;
    typedef enum bit {ODD=0, EVEN=1} EPS_e;
    typedef enum bit [1:0] {DATA_5_BIT=2'b00, DATA_6_BIT=2'b01, DATA_7_BIT=2'b10, DATA_8_BIT=2'b11} WLS_e;
    typedef enum bit {STOP_1_BIT=1'b0, STOP_2_BIT=1'b1} STB_e;

    rand OSM_SEL_e OSM_SEL;
    rand int unsigned desired_baudrate;
    rand int unsigned uart_frequency;
    bit unsigned [15:0] divisor;
    rand BGE_e BGE;
    rand EPS_e EPS;
    rand PEN_e PEN;
    rand STB_e STB;
    rand WLS_e WLS;

    function new(string name="configuration");
        super.new(name);
    endfunction

    constraint bge_c {BGE==1'b1;}

    constraint dut_support_c {
        desired_baudrate inside {2400,4800,9600,19200,38400,57600,76800,115200};
        uart_frequency inside {50,100,150,200,250,300,350,400};
    }

    function void divisor_generate();
        if(!OSM_SEL) begin
            divisor = (uart_frequency*1000000)/(desired_baudrate*16);
        end else begin
            divisor = (uart_frequency*1000000)/(desired_baudrate*13);
        end
    endfunction

    function realtime get_bit_time_ns();
        return 1.0e9/desired_baudrate;
    endfunction
endclass