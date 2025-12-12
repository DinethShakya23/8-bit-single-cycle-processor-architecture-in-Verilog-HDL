module InstructionSplitter(INSTRUCTION, OPCODE, IMMEDIATE, READREG2, READREG1, WRITEREG, OFFSET);
  //port declaration
  input [31:0]  INSTRUCTION;  
  output reg [7:0] OPCODE, IMMEDIATE, OFFSET;
  output reg [2:0] READREG1, READREG2, WRITEREG;

  


  //modify outputs whenever the INSTRUCTION changes
  always @(INSTRUCTION) begin
        OPCODE = INSTRUCTION[31:24];
        READREG1 = INSTRUCTION[10:8];
        IMMEDIATE = INSTRUCTION[7:0];
        READREG2 = INSTRUCTION[2:0];
        WRITEREG = INSTRUCTION[18:16];
        OFFSET = INSTRUCTION[23:16];

      
    end

endmodule

