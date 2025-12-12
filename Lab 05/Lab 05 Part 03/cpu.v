include "alu.v"
include "reg_file.v"

module cpu(instruction,pc,reset,clk);    //port decleration
    
input [31:0] instruction,
input Reset,clk,
output [31:0] PC,

//assigning wires to split the instruction

wire[7:0] opcode,
