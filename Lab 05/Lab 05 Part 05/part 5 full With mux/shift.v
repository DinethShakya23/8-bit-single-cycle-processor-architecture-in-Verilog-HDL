//lofical shift module (contains shift left and shift right operations)
module LogicalShift(L_result, operand, sel_shamt);
    input [7:0] operand, sel_shamt;       // operand - 8 bit input data to be shifted
                                          // sel_shamt - 8 bit input which contains selector bit and shift amount
    output [7:0] L_result;                // 8 bit output result
    wire sel_bit;                         // selects shift direction (0 for left and 1 for right shift)
    wire [3:0] shamt;                     // 4 bit shift amount

    assign shamt = sel_shamt[2:0];        // Assign the shift amount from the lower 3 bits of sel_shamt
    assign sel_bit = sel_shamt[7];        // Assign the shift direction from the MSB of sel_shamt

    // Intermediate connections between MUX layers for left and right shifts
    wire [7:0] left_shift_1, left_shift_2, left_shift_3;
    wire [7:0] right_shift_1, right_shift_2, right_shift_3;

    // Left Shift MUX Layers 1
    assign left_shift_1[0] = (shamt[0] ? 1'b0 : operand[0]);
    assign left_shift_1[1] = (shamt[0] ? operand[0] : operand[1]);
    assign left_shift_1[2] = (shamt[0] ? operand[1] : operand[2]);
    assign left_shift_1[3] = (shamt[0] ? operand[2] : operand[3]);
    assign left_shift_1[4] = (shamt[0] ? operand[3] : operand[4]);
    assign left_shift_1[5] = (shamt[0] ? operand[4] : operand[5]);
    assign left_shift_1[6] = (shamt[0] ? operand[5] : operand[6]);
    assign left_shift_1[7] = (shamt[0] ? operand[6] : operand[7]);

    //Layer 2
    assign left_shift_2[0] = (shamt[1] ? 1'b0 : left_shift_1[0]);
    assign left_shift_2[1] = (shamt[1] ? 1'b0 : left_shift_1[1]);
    assign left_shift_2[2] = (shamt[1] ? left_shift_1[0] : left_shift_1[2]);
    assign left_shift_2[3] = (shamt[1] ? left_shift_1[1] : left_shift_1[3]);
    assign left_shift_2[4] = (shamt[1] ? left_shift_1[2] : left_shift_1[4]);
    assign left_shift_2[5] = (shamt[1] ? left_shift_1[3] : left_shift_1[5]);
    assign left_shift_2[6] = (shamt[1] ? left_shift_1[4] : left_shift_1[6]);
    assign left_shift_2[7] = (shamt[1] ? left_shift_1[5] : left_shift_1[7]);

    //Layer 3
    assign left_shift_3[0] = (shamt[2] ? 1'b0 : left_shift_2[0]);
    assign left_shift_3[1] = (shamt[2] ? 1'b0 : left_shift_2[1]);
    assign left_shift_3[2] = (shamt[2] ? 1'b0 : left_shift_2[2]);
    assign left_shift_3[3] = (shamt[2] ? 1'b0 : left_shift_2[3]);
    assign left_shift_3[4] = (shamt[2] ? left_shift_2[0] : left_shift_2[4]);
    assign left_shift_3[5] = (shamt[2] ? left_shift_2[1] : left_shift_2[5]);
    assign left_shift_3[6] = (shamt[2] ? left_shift_2[2] : left_shift_2[6]);
    assign left_shift_3[7] = (shamt[2] ? left_shift_2[3] : left_shift_2[7]);

    // Right Shift MUX Layers 1
    assign right_shift_1[0] = (shamt[0] ? operand[1] : operand[0]);
    assign right_shift_1[1] = (shamt[0] ? operand[2] : operand[1]);
    assign right_shift_1[2] = (shamt[0] ? operand[3] : operand[2]);
    assign right_shift_1[3] = (shamt[0] ? operand[4] : operand[3]);
    assign right_shift_1[4] = (shamt[0] ? operand[5] : operand[4]);
    assign right_shift_1[5] = (shamt[0] ? operand[6] : operand[5]);
    assign right_shift_1[6] = (shamt[0] ? operand[7] : operand[6]);
    assign right_shift_1[7] = (shamt[0] ? 1'b0 : operand[7]);

    //Layer 2
    assign right_shift_2[0] = (shamt[1] ? right_shift_1[2] : right_shift_1[0]);
    assign right_shift_2[1] = (shamt[1] ? right_shift_1[3] : right_shift_1[1]);
    assign right_shift_2[2] = (shamt[1] ? right_shift_1[4] : right_shift_1[2]);
    assign right_shift_2[3] = (shamt[1] ? right_shift_1[5] : right_shift_1[3]);
    assign right_shift_2[4] = (shamt[1] ? right_shift_1[6] : right_shift_1[4]);
    assign right_shift_2[5] = (shamt[1] ? right_shift_1[7] : right_shift_1[5]);
    assign right_shift_2[6] = (shamt[1] ? 1'b0 : right_shift_1[6]);
    assign right_shift_2[7] = (shamt[1] ? 1'b0 : right_shift_1[7]);

    //Later 3
    assign right_shift_3[0] = (shamt[2] ? right_shift_2[4] : right_shift_2[0]);
    assign right_shift_3[1] = (shamt[2] ? right_shift_2[5] : right_shift_2[1]);
    assign right_shift_3[2] = (shamt[2] ? right_shift_2[6] : right_shift_2[2]);
    assign right_shift_3[3] = (shamt[2] ? right_shift_2[7] : right_shift_2[3]);
    assign right_shift_3[4] = (shamt[2] ? 1'b0 : right_shift_2[4]);
    assign right_shift_3[5] = (shamt[2] ? 1'b0 : right_shift_2[5]);
    assign right_shift_3[6] = (shamt[2] ? 1'b0 : right_shift_2[6]);
    assign right_shift_3[7] = (shamt[2] ? 1'b0 : right_shift_2[7]);

    // Final MUX to select between left and right shift results
    
    assign #2 L_result = ( (sel_bit == 1'b0) ? left_shift_3 : right_shift_3);

endmodule




//arithmatic right shift module
module arithmetic_R_Shift(Data, shift_am, sra_result);

    input [7:0] Data;                 // 8-bit input data to be shifted
    input [7:0] shift_am;             // 8-bit input for the shift amount
    output [7:0] sra_result;          // 8-bit output for the arithmetic right shift result

    wire [7:0] stage1, stage2, stage3;

    // First stage of shifting
    mux2x1 m00(stage1[0], Data[0], Data[1], shift_am[0]);
    mux2x1 m01(stage1[1], Data[1], Data[2], shift_am[0]);
    mux2x1 m02(stage1[2], Data[2], Data[3], shift_am[0]);
    mux2x1 m03(stage1[3], Data[3], Data[4], shift_am[0]);
    mux2x1 m04(stage1[4], Data[4], Data[5], shift_am[0]);
    mux2x1 m05(stage1[5], Data[5], Data[6], shift_am[0]);
    mux2x1 m06(stage1[6], Data[6], Data[7], shift_am[0]);
    mux2x1 m07(stage1[7], Data[7], Data[7], shift_am[0]);

    // Second stage of shifting
    mux2x1 m10(stage2[0], stage1[0], stage1[2], shift_am[1]);
    mux2x1 m11(stage2[1], stage1[1], stage1[3], shift_am[1]);
    mux2x1 m12(stage2[2], stage1[2], stage1[4], shift_am[1]);
    mux2x1 m13(stage2[3], stage1[3], stage1[5], shift_am[1]);
    mux2x1 m14(stage2[4], stage1[4], stage1[6], shift_am[1]);
    mux2x1 m15(stage2[5], stage1[5], stage1[7], shift_am[1]);
    mux2x1 m16(stage2[6], stage1[6], stage1[7], shift_am[1]);
    mux2x1 m17(stage2[7], stage1[7], stage1[7], shift_am[1]);

    // Third stage of shifting
    mux2x1 m20(stage3[0], stage2[0], stage2[4], shift_am[2]);
    mux2x1 m21(stage3[1], stage2[1], stage2[5], shift_am[2]);
    mux2x1 m22(stage3[2], stage2[2], stage2[6], shift_am[2]);
    mux2x1 m23(stage3[3], stage2[3], stage2[7], shift_am[2]);
    mux2x1 m24(stage3[4], stage2[4], stage2[7], shift_am[2]);
    mux2x1 m25(stage3[5], stage2[5], stage2[7], shift_am[2]);
    mux2x1 m26(stage3[6], stage2[6], stage2[7], shift_am[2]);
    mux2x1 m27(stage3[7], stage2[7], stage2[7], shift_am[2]);

    // Fourth stage of shifting
    mux2x1 m30(sra_result[0], stage3[0], stage3[4], shift_am[3]);
    mux2x1 m31(sra_result[1], stage3[1], stage3[5], shift_am[3]);
    mux2x1 m32(sra_result[2], stage3[2], stage3[6], shift_am[3]);
    mux2x1 m33(sra_result[3], stage3[3], stage3[7], shift_am[3]);
    mux2x1 m34(sra_result[4], stage3[4], stage3[7], shift_am[3]);
    mux2x1 m35(sra_result[5], stage3[5], stage3[7], shift_am[3]);
    mux2x1 m36(sra_result[6], stage3[6], stage3[7], shift_am[3]);
    mux2x1 m37(sra_result[7], stage3[7], stage3[7], shift_am[3]);

endmodule

module mux2x1(out, in0, in1, sel);
    input in0, in1, sel;
    output out;
    assign out = sel ? in1 : in0;
endmodule



//arithmatic right rotate module
module rotate_Right(ror_result, Data_, sh_amt);

    input [7:0] Data_, sh_amt;            // Data_ - 8-bit input data to be rotated
                                          // sh_amt - 8-bit input for the shift amount
    output [7:0] ror_result;              // 8-bit output for the rotate right result

    // Intermediate connections between MUX layers
    wire [7:0] rotate_1, rotate_2, rotate_3;

    // Layer 1: Rotate by 1 bit
    assign rotate_1[0] = Data_[7];
    assign rotate_1[1] = Data_[0];
    assign rotate_1[2] = Data_[1];
    assign rotate_1[3] = Data_[2];
    assign rotate_1[4] = Data_[3];
    assign rotate_1[5] = Data_[4];
    assign rotate_1[6] = Data_[5];
    assign rotate_1[7] = Data_[6];

    // Layer 2: Rotate by 2 bits
    assign rotate_2[0] = rotate_1[6];
    assign rotate_2[1] = rotate_1[7];
    assign rotate_2[2] = rotate_1[0];
    assign rotate_2[3] = rotate_1[1];
    assign rotate_2[4] = rotate_1[2];
    assign rotate_2[5] = rotate_1[3];
    assign rotate_2[6] = rotate_1[4];
    assign rotate_2[7] = rotate_1[5];

    // Layer 3: Rotate by 4 bits
    assign rotate_3[0] = rotate_2[4];
    assign rotate_3[1] = rotate_2[5];
    assign rotate_3[2] = rotate_2[6];
    assign rotate_3[3] = rotate_2[7];
    assign rotate_3[4] = rotate_2[0];
    assign rotate_3[5] = rotate_2[1];
    assign rotate_3[6] = rotate_2[2];
    assign rotate_3[7] = rotate_2[3];

    // Final MUX layer to select the correct output based on the shift amount
    assign ror_result = (sh_amt[3] ? rotate_3 : 8'b0) |
                        (sh_amt[2] ? rotate_2 : 8'b0) |
                        (sh_amt[1] ? rotate_1 : 8'b0) |
                        (sh_amt[0] ? {Data_[0], Data_[7:1]} : Data_);

endmodule





