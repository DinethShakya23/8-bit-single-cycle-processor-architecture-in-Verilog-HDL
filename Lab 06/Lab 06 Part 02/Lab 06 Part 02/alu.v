`include "FORWARD.v"
`include "ADD.v"
`include "OR.v"
`include "AND.v"
`include "MULT.v"
`include "shift.v"

`timescale 1ns/100ps


module alu(DATA1, DATA2, RESULT, SELECT, ZERO);

    // initailize input ports
    input [7:0] DATA1, DATA2;
    input [0:2] SELECT;
    // initailize output ports
    output [7:0] RESULT;
    output ZERO;

    // make wires for connect each module's outputs to the mux
    wire [7:0] forward_result, add_result, and_result, or_result, mult_result, sra_result, sl_result, ror_result;

    // make instances of for each module
    // FORWARD - alu_forward
    // ADD     - alu_add
    // AND     - alu_and
    // OR      - alu_or
    // MULT    - alu_mult
    // SL      - alu_sl
    // SRA     - alu_sra
    // ROR     - alu_ror
    // connect each module's relevant input and output
    FORWARD alu_forward(DATA2, forward_result);
    ADD alu_add(DATA1, DATA2, add_result);
    AND alu_and(DATA1, DATA2, and_result);
    OR alu_or(DATA1, DATA2, or_result);
    mult alu_mult(DATA1, DATA2, mult_result);
    arithmaic_R_Shift alu_sra(sra_result,DATA1, DATA2);
    LogicalShift alu_sl(sl_result, DATA1, DATA2);

    // get the zero signal
    ZERO_SIGNAL zero_signal(add_result, ZERO);
    

    // instantiation of the mux
    // connect all the the module's output to the mux 
    // select a input as the selection
    MUX mux(forward_result, add_result, and_result, or_result, mult_result, sra_result, sl_result, ror_result, RESULT, SELECT);

endmodule

// Module to get to ZERO signal
module ZERO_SIGNAL(add_result, ZERO);

    // initailize input ports
    input [7:0] add_result;
    // output port
    output ZERO;

    // assign the zero value
    assign ZERO =  (add_result == 0)  ? 1'b1 : 1'b0;

endmodule


// MUX module
// select a inputs for the inputs
// map it to the ouput reference to the selection bits
// Inputs  - forward_result, add_result, and_result, or_result, SELECT
// Outputs - RESULT
module MUX(forward_result, add_result, and_result, or_result, mult_result, sra_result, sl_result, ror_result, RESULT, SELECT);

    // initailize input ports
    input [7:0] forward_result, add_result, and_result, or_result, mult_result, sra_result, sl_result, ror_result;
    input [2:0] SELECT;
    // initailize output ports
    output reg [7:0] RESULT;

    // set a always block to trigger when changing 
    // forward_result, add_result, and_result, or_result, SELECT
    // thus, if these inputs are change the output is change reference to selection bits
    always @(forward_result, add_result, and_result, or_result, mult_result, sra_result, sl_result, ror_result, SELECT) begin
        
        // case block to check the select bit
        // give the result value 
        case(SELECT)

            // selection for FORWARD
            3'b000 : RESULT = forward_result;
            // selection for ADD
            3'b001 : RESULT = add_result;
            // selection for AND
            3'b010 : RESULT = and_result;
            // selection for OR
            3'b011 : RESULT = or_result;
            // selection for MULT
            3'b100 : RESULT = mult_result;
            // selection of logical shift
            3'b101 : RESULT = sl_result;
            // selection of SRA
            3'b110 : RESULT = sra_result;
            // selection of ROR
            3'b111 : RESULT = ror_result;

            // deafult routing
            default : RESULT = 0;
        endcase

    end

endmodule

//2x1 1-bit mux module for get the branch signal
module mux_branch(DATA1, SELECT, OUTPUT);

    input DATA1; // input data to the mux
    input [1:0] SELECT; // selector bit
    output reg OUTPUT; // output from the mux

    // select whether to branch or not
    // if the branch equal signal is on the pass the zero signal 
    // if the branch not equal signal is on the pass the not zero signal 
    // if branch is zero the output 1'b0
    always @(DATA1, SELECT) begin 

        case(SELECT)

            2'b00: OUTPUT = 1'b0;

            2'b01: OUTPUT = DATA1;

            2'b10: OUTPUT = ~DATA1;

        endcase

    end

endmodule

//2x1 8-bit mux module for transfer data
module  Multiplexer_2x1 (
    input [7:0] dataInA, dataInB,
    input selectInput,
    output reg [7:0] outputData
);

// Modify Y, whenever inputs change
    always @(dataInA, dataInB, selectInput) 
    begin
        case (selectInput)
            1'b0: outputData = dataInA;   // If selectInput is 0, outputData is equal to dataInA
            1'b1: outputData = dataInB;   // If selectInput is 1, outputData is equal to dataInB
            default: outputData = 0;      // If selectInput is neither 0 nor 1, outputData is set to 0
        endcase
    end

endmodule

//2x1 32-bit mux module for transfer data
module mux_32(DATA1, DATA2, SELECT, OUTPUT);

    input [31:0] DATA1, DATA2; // input data to the mux
    input SELECT; // selector bit
    output reg [31:0] OUTPUT; // output from the mux

    always @(DATA1, DATA2, SELECT) begin 

        if (SELECT) //select= 1, data 2 is selected from the mux
            OUTPUT = DATA2;
        else // else data 1 is selected
            OUTPUT = DATA1;

    end

endmodule

// adder to add the offset of the jump/branch instruction
module pc_adder(DATA1, DATA2, RESULT);

    // declare the ports
    input signed [31:0] DATA1;
    input signed [7:0] DATA2;
    output [31:0] RESULT;

    // assign the added value
    assign #2 RESULT = DATA1 + DATA2 * 4;

endmodule

module twosComplement(
    input [7:0] inputData,
    output reg [7:0] outputData
);

    // Intermediate step to invert the input data
    wire [7:0] invertedData = ~inputData;

    // Intermediate step to create a 1-bit carry for the addition
    wire carryBit = 8'd1;

    // Perform the addition with the carry bit
    always @* begin
        outputData = invertedData + carryBit;
    end

endmodule

// module to revers a 8-bit bit stream
// if SELECT  = 1, the reverse or not
module revers(DATA, OUTPUT, SELECT);

    // declare ports
    input SELECT;
    input [7:0] DATA;
    output reg [7:0] OUTPUT;

    // if SELECT = 1, give the reversed data
    // if SELECT = 0, give the data
    always @(DATA, SELECT) begin 

        if (SELECT) begin //select = 1, data revers
            // delay for reverse
            #1
            for (integer i=0; i<8; i++)
                OUTPUT[i] = DATA[7-i];
        end
        else // else data is selected
            OUTPUT = DATA;

    end

endmodule