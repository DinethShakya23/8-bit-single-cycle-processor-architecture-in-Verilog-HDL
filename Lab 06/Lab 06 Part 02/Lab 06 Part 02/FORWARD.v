`timescale 1ns/100ps
module FORWARD(
    input [7:0] DATA2, //8 bit input
    output [7:0] f_result //8 bit output
);
    assign #1 f_result = DATA2; //FORWARD with 1 unit delay
endmodule