`timescale 1ns/100ps
module OR(
    input [7:0] DATA1,DATA2, //8 bit input x 2
    output [7:0] or_result //8 bit output
);
    assign #1 or_result = DATA1 | DATA2; //OR with 1 unit delay
endmodule