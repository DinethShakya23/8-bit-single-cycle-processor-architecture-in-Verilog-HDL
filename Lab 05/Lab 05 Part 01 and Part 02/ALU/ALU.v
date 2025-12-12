//LAB 05 PART 01
//Group No. :- 18

//ALU module
module ALU(DATA1, DATA2, SELECT, RESULT); //port decleration
    input [7:0]DATA1,DATA2;               //8 bits 2 input ports
    input [2:0] SELECT;                   //3 bit 1 input port
    output reg [7:0] RESULT;              //8 bit 1 output port

wire [7:0] resultAdd, resultForward, resultAnd, resultOr; //4 wires to store the intermediate results

adder adder_Inst(DATA1,DATA2,resultAdd);      //add module instance
forwarder forward_Inst(DATA2,resultForward);  //forward module instance
and_gate and_Inst(DATA1,DATA2,resultAnd);     //AND gate module instance
or_gate or_Inst(DATA1,DATA2,resultOr);        //Or gate module instance

//multiplexer for the selector
always @(DATA1,DATA2,SELECT) begin
    case(SELECT)
        3'b000: RESULT = resultForward;    //if SELECT = 0, resultForward is the output
        3'b001: RESULT = resultAdd;        //if SELECT = 1, resultAdd is the output
        3'b010: RESULT = resultAnd;        //if SELECT = 2, resultAnd is the output
        3'b011: RESULT =  resultOr;        //if SELECT = 3, resultOr is the output

    endcase
end
endmodule

//adder module
module adder(                  
    input [7:0] DATA1,DATA2,  //8 bit 2 inputs
    output [7:0] result0      //8 bit output
);
assign #2 result0 = DATA1 + DATA2;  //continuous assignment for addition with 2 time unit delay
endmodule

//module to farward the DATA2 input to the result
module forwarder(
    input [7:0] DATA2,    //8 bit 1 input
    output [7:0] result1  //8 bit 1 output 
);
assign #1 result1 = DATA2;  //cantinuous assignment for forward with 1 time unitdelay
endmodule

//module for AND operation
module and_gate(
    input [7:0] DATA1,DATA2,    //8 bit 2 inputs
    output [7:0] result2        //8 bit 1 output
);
assign #1 result2 = DATA1 & DATA2;    //continuous assignment for AND operation with 1 time unit delay
endmodule

//module for OR operation
module or_gate(
    input[7:0] DATA1,DATA2,    //8 bir 2 inputs
    output [7:0] result3       //8 bit 1 output
);
assign #1 result3 = DATA1 | DATA2;    //continuous assinment for OR operation with 1 time unit dalay
endmodule 




