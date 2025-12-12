`include "FULLADDER.v"
`timescale 1ns/100ps

module mult(
    input [7:0] DATA1,DATA2, //8 bit input x 2
    output [15:0] result //16 bit output
);
    wire w0;
    wire c0;
    wire p0;
    wire [15:0] mult_result;

    /*//layer 
    and (w,DATA1[7],DATA2[]);
    and (w,DATA1[6],DATA2[]);
    and (w,DATA1[5],DATA2[]);
    and (w,DATA1[4],DATA2[]);
    and (w,DATA1[3],DATA2[]);
    and (w,DATA1[2],DATA2[]);
    and (w,DATA1[1],DATA2[]);
    and (w,DATA1[0],DATA2[]); 
    */
    // layer 1
    and (w0,DATA1[7],DATA2[0]);
    and (w1,DATA1[6],DATA2[0]);
    and (w2,DATA1[5],DATA2[0]);
    and (w3,DATA1[4],DATA2[0]);
    and (w4,DATA1[3],DATA2[0]);
    and (w5,DATA1[2],DATA2[0]);
    and (w6,DATA1[1],DATA2[0]);
    and (mult_result[0],DATA1[0],DATA2[0]);
    //layer 2
    and (w7,DATA1[7],DATA2[1]);
    and (w8,DATA1[6],DATA2[1]);
    and (w9,DATA1[5],DATA2[1]);
    and (w10,DATA1[4],DATA2[1]);
    and (w11,DATA1[3],DATA2[1]);
    and (w12,DATA1[2],DATA2[1]);
    and (w13,DATA1[1],DATA2[1]);
    and (w14,DATA1[0],DATA2[1]);
    //layer 3
    and (w15,DATA1[7],DATA2[2]);
    and (w16,DATA1[6],DATA2[2]);
    and (w17,DATA1[5],DATA2[2]);
    and (w18,DATA1[4],DATA2[2]);
    and (w19,DATA1[3],DATA2[2]);
    and (w20,DATA1[2],DATA2[2]);
    and (w21,DATA1[1],DATA2[2]);
    and (w22,DATA1[0],DATA2[2]);
    //layer 4
    and (w23,DATA1[7],DATA2[3]);
    and (w24,DATA1[6],DATA2[3]);
    and (w25,DATA1[5],DATA2[3]);
    and (w26,DATA1[4],DATA2[3]);
    and (w27,DATA1[3],DATA2[3]);
    and (w28,DATA1[2],DATA2[3]);
    and (w29,DATA1[1],DATA2[3]);
    and (w30,DATA1[0],DATA2[3]);
    //layer 5
    and (w31,DATA1[7],DATA2[4]);
    and (w32,DATA1[6],DATA2[4]);
    and (w33,DATA1[5],DATA2[4]);
    and (w34,DATA1[4],DATA2[4]);
    and (w35,DATA1[3],DATA2[4]);
    and (w36,DATA1[2],DATA2[4]);
    and (w37,DATA1[1],DATA2[4]);
    and (w38,DATA1[0],DATA2[4]);
    //layer 6
    and (w39,DATA1[7],DATA2[5]);
    and (w40,DATA1[6],DATA2[5]);
    and (w41,DATA1[5],DATA2[5]);
    and (w42,DATA1[4],DATA2[5]);
    and (w43,DATA1[3],DATA2[5]);
    and (w44,DATA1[2],DATA2[5]);
    and (w45,DATA1[1],DATA2[5]);
    and (w46,DATA1[0],DATA2[5]);

    //layer 7
    and (w47,DATA1[7],DATA2[6]);
    and (w48,DATA1[6],DATA2[6]);
    and (w49,DATA1[5],DATA2[6]);
    and (w50,DATA1[4],DATA2[6]);
    and (w51,DATA1[3],DATA2[6]);
    and (w52,DATA1[2],DATA2[6]);
    and (w53,DATA1[1],DATA2[6]);
    and (w54,DATA1[0],DATA2[6]);

    //layer 8
    and (w55,DATA1[7],DATA2[7]);
    and (w56,DATA1[6],DATA2[7]);
    and (w57,DATA1[5],DATA2[7]);
    and (w58,DATA1[4],DATA2[7]);
    and (w59,DATA1[3],DATA2[7]);
    and (w60,DATA1[2],DATA2[7]);
    and (w61,DATA1[1],DATA2[7]);
    and (w62,DATA1[0],DATA2[7]);  

    // layer 1
    FULLADDER f0 (w6,w14,1'b0,c0,mult_result[1]);
    FULLADDER f1 (w5,w13,1'b0,c1,p0);
    FULLADDER f2 (w4,w12,1'b0,c2,p1);
    FULLADDER f3 (w3,w11,1'b0,c3,p2);
    FULLADDER f4 (w2,w10,1'b0,c4,p3);
    FULLADDER f5 (w1,w9,1'b0,c5,p4);
    FULLADDER f6 (w0,w8,1'b0,c6,p5);

    //layer 2
    FULLADDER f7 (c0,w22,p0,c7,mult_result[2]);
    FULLADDER f8 (c1,w21,p1,c8,p6);
    FULLADDER f9 (c2,w20,p2,c9,p7);
    FULLADDER f10 (c3,w19,p3,c10,p8);
    FULLADDER f11 (c4,w18,p4,c11,p9);
    FULLADDER f12 (c5,w17,p5,c12,p10);
    FULLADDER f13 (c6,w16,w7,c13,p11);

    //layer 3
    FULLADDER f14 (c7,w30,p6,c14,mult_result[3]);
    FULLADDER f15 (c8,w29,p7,c15,p12);
    FULLADDER f16 (c9,w28,p8,c16,p13);
    FULLADDER f17 (c10,w27,p9,c17,p14);
    FULLADDER f18 (c11,w26,p10,c18,p15);
    FULLADDER f19 (c12,w25,p11,c19,p16);
    FULLADDER f20 (c13,w24,w15,c20,p17);

    //layer 4
    FULLADDER f21 (c14,w38,p12,c21,mult_result[4]);
    FULLADDER f22 (c15,w37,p13,c22,p18);
    FULLADDER f23 (c16,w36,p14,c23,p19);
    FULLADDER f24 (c17,w35,p15,c24,p20);
    FULLADDER f25 (c18,w34,p16,c25,p21);
    FULLADDER f26 (c19,w33,p17,c26,p22);
    FULLADDER f27 (c20,w32,w23,c27,p23);

    //layer 5
    FULLADDER f28 (c21,w46,p18,c28,mult_result[5]);
    FULLADDER f29 (c22,w45,p19,c29,p24);
    FULLADDER f30 (c23,w44,p20,c30,p25);
    FULLADDER f31 (c24,w43,p21,c31,p26);
    FULLADDER f32 (c25,w42,p22,c32,p27);
    FULLADDER f33 (c26,w41,p23,c33,p28);
    FULLADDER f34 (c27,w40,w31,c34,p29);

    //layer 6
    FULLADDER f35 (c28,w54,p24,c35,mult_result[6]);
    FULLADDER f36 (c29,w53,p25,c36,p30);
    FULLADDER f37 (c30,w52,p26,c37,p31);
    FULLADDER f38 (c31,w51,p27,c38,p32);
    FULLADDER f39 (c32,w50,p28,c39,p33);
    FULLADDER f40 (c33,w49,p29,c40,p34);
    FULLADDER f41 (c34,w48,w39,c41,p35);

    //layer 7
    FULLADDER f42 (c35,w62,p30,c42,mult_result[7]);
    FULLADDER f43 (c36,w61,p31,c43,p36);
    FULLADDER f44 (c37,w60,p32,c44,p37);
    FULLADDER f45 (c38,w59,p33,c45,p38);
    FULLADDER f46 (c39,w58,p34,c46,p39);
    FULLADDER f47 (c40,w57,p35,c47,p40);
    FULLADDER f48 (c41,w56,w47,c48,p41);

    //layer 8
    FULLADDER f49 (c42,1'b0,p36,c49,mult_result[8]);
    FULLADDER f50 (c43,c49,p37,c50,mult_result[9]);
    FULLADDER f51 (c44,c50,p38,c51,mult_result[10]);
    FULLADDER f52 (c45,c51,p39,c52,mult_result[11]);
    FULLADDER f53 (c46,c52,p40,c53,mult_result[12]);
    FULLADDER f54 (c47,c53,p41,c54,mult_result[13]);
    FULLADDER f55 (c48,c54,w55,mult_result[15],mult_result[14]);

    assign #3 result = mult_result; 




   





endmodule