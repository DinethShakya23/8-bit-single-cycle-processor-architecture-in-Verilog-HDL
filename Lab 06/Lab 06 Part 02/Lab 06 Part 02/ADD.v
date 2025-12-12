`timescale 1ns/100ps
module ADD(
    input [7:0] DATA1,DATA2, //8 bit input x 2
    output [7:0] add_result //8 bit output
);
    assign #2 add_result = DATA1+DATA2; //ADD with 2 unit delay
endmodule