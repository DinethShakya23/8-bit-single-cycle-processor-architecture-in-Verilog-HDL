`timescale 1ns/100ps
module AND(
    input [7:0] DATA1,DATA2, //8 bit input x 2
    output [7:0] and_result //8 bit output
);
    assign #1 and_result = DATA1 & DATA2; //AND with 1 unit delay
endmodule