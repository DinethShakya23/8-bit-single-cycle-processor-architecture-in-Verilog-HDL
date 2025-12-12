`timescale 1ns/100ps
module FULLADDER (
    input bit1,bit2,cin,
    output cout,sum
);
    wire w1,w2,w3,w4;       //Internal connections

    xor(w1,bit1,bit2);
    xor(sum,w1,cin);        //Sum output

    and(w2,bit1,bit2);
    and(w3,bit2,cin);
    and(w4,cin,bit1);

    or(cout,w2,w3,w4); 
endmodule