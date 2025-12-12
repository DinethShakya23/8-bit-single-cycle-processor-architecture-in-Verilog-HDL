//lofical shift module (contains shift left and shift right operations)
`timescale 1ns/100ps
module LogicalShift(L_result,operand,sel_shamt);

    input [7:0] operand,sel_shamt;       //operand - 8 bit input data to be shifted,  
                                         //sel_shamt - 8 bit input which contains selecter bit and shift amount
    output reg[7:0] L_result;            //8 bit output result
    wire sel_bit;                        //selects shift direction( 0 for left and 1 for right shift)
    wire [3:0] shamt;                    //4 bit shift amount

    assign shamt = sel_shamt[3:0];      //Assign the shift amount from the lower 4 bits of sel_shamt
    assign sel_bit = sel_shamt[7];      //Assign the shift direction from the MSB of sel_shamt
    
    // Always block for shifting operation
    always @(operand,sel_shamt)
    begin
        #2
        case(sel_bit)
            1'b0:begin
                // Logical left shift
                
                L_result = operand;
                for (integer i=0;i<shamt;i++)
                    L_result = {L_result[6:0],1'b0};
            end

            1'b1:begin
                // Logical right shift
                
                L_result = operand;
                for (integer i=0;i<shamt;i++)
                    L_result = {1'b0,L_result[7:1]};
            end
        endcase
    end
endmodule

//arithmatic right shift module
module arithmaic_R_Shift(Data,shift_am,sra_result);

    input [7:0] Data,shift_am;         //Data     - 8-bit input data to be shifted
                                       //shift_am - 8 bit input for the shift amount
    output reg [7:0] sra_result;       // 8-bit output for the arithmetic right shift result

    // Always block for arithmetic right shift
    always @(Data,shift_am)
    begin
        #2
        sra_result = Data;
        for(integer i = 0 ;i<shift_am;i++)
            sra_result = {sra_result[7],sra_result[7:1]};
    end
endmodule

//arithmatic right rotate module
module rotate_Right(Data_,sh_amt,ror_result);

    input[7:0] Data_,sh_amt;
    output reg [7:0] ror_result;

    // Always block for rotate right operation
    always @(Data_,sh_amt)
    begin
        #2
        ror_result = Data_;
        for( integer i = 0;i<sh_amt;i++)
            ror_result = {ror_result[0],ror_result[7:1]};
    end
endmodule




