//LAB 05 PART 01 Testbench
//Group No. :- 18

`include "ALU.v"    //preprocessor directive to include the contents of the file "ALU.v"

//definr the testbench module
module testbench;
    
    //port decleration
    reg [7:0] OPERAND1, OPERAND2;    //8 bit 2 input operands
    reg [2:0] ALUOP;                 //3 bit 1 ALU operation selector 
    wire [7:0] ALURESULT;            //8 bit 1 Output result

    //initializing the ALU module
    ALU test_run(OPERAND1, OPERAND2, ALUOP, ALURESULT);

    initial begin
        //initial values for OPERAND1 AND OPERAND2
        OPERAND1 = 1;  //operand1 = 1 (initially)
        OPERAND2 = 0;  //operand2 = 0 (initially)
        ALUOP = 3'b000;           //select FORWARD operation (initially) 

        
        #10 OPERAND1 = 8'b00000101;    //operand1 = 5 (after 10 time units)
        #15 OPERAND2 = 8'b00000100;   //operand2 = 4 (after 25 time units)
        #5 OPERAND1 = 8'b00100000;   //operand1 = 32 (after 30 time units)
        #5 ALUOP = 3'b010;           //select AND operation (after 35 time units)
        #10 OPERAND2 = 8'b00100100;   //operand2 = 36 (after 45 time units)
        #5 ALUOP = 3'b001;          //select ADD operation (after 50 time units)
        #10 ALUOP = 3'b011;         //select OR operation (after 60 time units) 
        #5 OPERAND1 = 8'b10000000;  //operand1 = 128 (after 65 time units)
        #5 ALUOP = 3'b001;          //select ADD operation (after 70 time units)
        #10 OPERAND1 = 8'b01000010;  //operand1 = 66 (after 80 time units)
        #10 ALUOP = 3'b010;         //select AND operation (after 90 time units)
        #10 OPERAND2 = 8'b00001111;  //operand2 = 15 (after 100 time units)
    end

//initial block for waveform dumping and monitoring
    initial begin
        $dumpfile("ALU_dumpfile.vcd");    //specify the VCD file waveform dumping
        $dumpvars(0, testbench);          //dump the variables of the testbench module
        //moniter the simulation time, operands, ALU operstion and result
        $monitor($time,  " OPERAND1 = %b, OPERAND2 = %b, ALUOP = %b, RESULT = %b\n", OPERAND1, OPERAND2, ALUOP, ALURESULT);
    end

endmodule