
`include "FORWARD.v"
`include "ADD.v"
`include "OR.v"
`include "AND.v"



module ALU (
    // Input and output port declarations
    input [7:0] DATA1, DATA2, // 8-bit input data
    input [2:0] SELECT, // 3-bit operation select
    output reg [7:0] RESULT, // 8-bit ALU result
    output reg zero // Zero flag indicating if result is zero
);

    // Intermediate wires to store results of different operations
    wire [7:0] results [3:0];

    // Instantiate forwarder module to forward DATA2
    FORWARD forward(DATA2, results[0]);

    // Instantiate adder module
    ADD add(DATA1, DATA2, results[1]);

    // Instantiate AND gate module
    AND and_module(DATA1, DATA2, results[2]);

    // Instantiate OR gate module
    OR or_module(DATA1, DATA2, results[3]);

    // Initialize zero flag
    initial begin
        zero = 1'b0; // Initially set zero flag to 0
    end

    // Always block to compute ALU result based on operation select
    always @(*) begin
        case (SELECT)
            // Select 0: Forward DATA2
            3'b000: begin
                RESULT = results[0];
            end

            // Select 1: Perform addition
            3'b001: begin
                RESULT = results[1]; // Set result to addition result
                zero = (results[1] == 8'b0); // Set zero flag if result is zero
            end

            // Select 2: Perform bitwise AND
            3'b010: begin
                RESULT = results[2]; // Set result to AND result
                zero = (results[2] == 8'b0); // Set zero flag if result is zero
            end

            // Select 3: Perform bitwise OR
            3'b011: begin
                RESULT = results[3]; // Set result to OR result
                zero = (results[3] == 8'b0); // Set zero flag if result is zero
            end

            // Default case: Reserved
            default: begin
                RESULT = 8'b00; // Set result to 0
                zero = 1'b0; // Clear zero flag
            end
        endcase
    end

endmodule
