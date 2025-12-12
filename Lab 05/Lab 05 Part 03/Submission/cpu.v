module cpu(PC, INSTRUCTION, CLK, RESET);
    input CLK,RESET;
    output [31:0] PC;
    input [31:0] INSTRUCTION;

    wire [7:0] OPCODE,IMMEDIATE;
    wire [2:0] READREG1,READREG2,WRITEREG;

    wire WRITEENABLE,ALUSRC,NEGATE;
    wire [2:0] ALUOP;

    wire [7:0] ALURESULT,REGOUT1,REGOUT2;
    wire [7:0] twosCompREGOUT2;

    wire [7:0] mux1OUT,mux2OUT;

    PCAdder AddPC(PC,CLK,RESET);
    CombinationalLogicUnit CombLogic(INSTRUCTION,OPCODE,IMMEDIATE,READREG1,READREG2,WRITEREG);
    ControlUnit Control(OPCODE,ALUOP,ALUSRC,NEGATE,WRITEENABLE);
    reg_file regf(ALURESULT,REGOUT1,REGOUT2,WRITEREG,READREG1,READREG2, WRITEENABLE, CLK, RESET);
    TwosComp negat(REGOUT2,twosCompREGOUT2);
    mux mux1(REGOUT2,twosCompREGOUT2,NEGATE,mux1OUT);
    mux mux2(IMMEDIATE,mux1OUT,ALUSRC,mux2OUT);
    alu Alu(REGOUT1,mux2OUT,ALURESULT,ALUOP);

endmodule

module CombinationalLogicUnit(INSTRUCTION,OPCODE,IMMEDIATE,READREG1,READREG2,WRITEREG);
    input [31:0] INSTRUCTION;
    output reg [7:0] OPCODE,IMMEDIATE;
    output reg [2:0] READREG1,READREG2,WRITEREG;

    always @(INSTRUCTION) begin
        OPCODE = INSTRUCTION[31:24];
        WRITEREG = INSTRUCTION[23:16];
        READREG1 = INSTRUCTION[15:8];
        READREG2 = INSTRUCTION[2:0];
        IMMEDIATE = INSTRUCTION[7:0]; 
    end
endmodule

module PCAdder(PC,CLK,RESET);
    input CLK,RESET;
    output reg [31:0] PC;

    reg [31:0] PCtemp;
    always @(posedge CLK) begin
    if(RESET) begin
        PC <= #1 0;
        PCtemp <= #1 0;
    end
    else PC <= #1 PCtemp;
    end  

    always @(PC)
       #1 PCtemp = PCtemp + 4;
endmodule


module ControlUnit(OPCODE,ALUOP,ALUSRC,NEGATE,WRITEENABLE);
    input [7:0] OPCODE;
    output reg WRITEENABLE,ALUSRC,NEGATE;
    output reg [2:0] ALUOP;

    always @(OPCODE) begin
        #1  // decoding delay
    case(OPCODE)

    8'b00000000:
        // Loadi: Load Immediate
        // ALU function: Forward
        // forward DATA2 into RESULT
        // select immediate for DATA2
        begin 
            ALUOP = 3'b000;
            WRITEENABLE = 1'b1;
            //NEGATE = 1'b0; //No need to assign a value to NEGATE.
            ALUSRC = 1'b0;
        end

    8'b00000001:
        // mov 
        // ALU function: Forward
        // Forward DATA2 into RESULT
        begin
            ALUOP = 3'b000;
            WRITEENABLE = 1'b1;
            NEGATE = 1'b0;
            ALUSRC = 1'b1;
        end

    8'b00000010:
        // add
        // ALU function: Add
        // adds DATA1 and DATA2
        begin
            ALUOP = 3'b001;
            WRITEENABLE = 1'b1;
            NEGATE = 1'b0;
            ALUSRC = 1'b1;
        end
    
    8'b00000011:
        // sub
        // ALU function: Add
        // adds -DATA2 and DATA1
        begin
            ALUOP = 3'b001;
            WRITEENABLE = 1'b1;
            NEGATE = 1'b1;
            ALUSRC = 1'b1;
        end

    8'b00000100:
        // and
        // ALU function: and
        begin
            ALUOP = 3'b010;
            WRITEENABLE = 1'b1;
            NEGATE = 1'b0;
            ALUSRC = 1'b1;
        end

    8'b00000101:
        // or
        // ALU function: or
        begin
            ALUOP = 3'b011;
            WRITEENABLE = 1'b1;
            NEGATE = 1'b0;
            ALUSRC = 1'b1;
        end
    endcase
    end
endmodule

module TwosComp(INPUT,OUTPUT);
    input [7:0] INPUT;
    output [7:0] OUTPUT;
    assign #1 OUTPUT = -INPUT;
endmodule

module mux(OPTION1,OPTION2,SELECT,OUT);
    input [7:0] OPTION1,OPTION2;
    input SELECT;
    output reg [7:0] OUT;
    always @(SELECT,OPTION1,OPTION2) begin
        case(SELECT)
            1'd0 : OUT = OPTION1;
            1'd1 : OUT = OPTION2;
        endcase
    end
endmodule