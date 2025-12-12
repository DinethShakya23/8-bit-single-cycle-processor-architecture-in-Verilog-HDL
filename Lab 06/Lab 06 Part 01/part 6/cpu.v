`include "alu.v"
`include "reg_file.v"
`include "instructionDevider.v"
`include "datamem.v"


module cpu(PC, INSTRUCTION, CLK, RESET,ADDRESS,WRITEDATA,READDATA,READ,WRITE,BUSYWAIT);

	//Input Port Declaration
	input [31:0] INSTRUCTION;
	input CLK, RESET;

	//Output Port Declaration
	output [31:0] PC;

	//Connections for Register File
	wire [2:0] READREG1, READREG2, WRITEREG;
	wire [7:0] REGOUT1, REGOUT2;
	reg WRITEENABLE;

	//Connections for ALU
	wire [7:0] OPERAND1, OPERAND2, ALURESULT;
	reg [2:0] ALUOP;
	wire ZERO;

	//Data memory
	output [7:0] ADDRESS,WRITEDATA;
	output reg READ,WRITE;
	input BUSYWAIT;
	input [7:0] READDATA;

	assign ADDRESS = ALURESULT;
	assign WRITEDATA = REGOUT1;

	reg DATASelect;
	wire [7:0] DATAmuxOut;

	wire write_enable_combined = WRITEENABLE && !BUSYWAIT;

	//Connections for negation MUX
	wire [7:0] negatedOp;
	wire [7:0] registerOp;
	reg signSelect;

	//Connections for immediate value MUX
	wire [7:0] IMMEDIATE;
	reg regSelect;

	//PC+4 value and PC value to be updated stored inside CPU
	wire [31:0] PCplus4;
	wire [31:0] PCout;
	

	//Connections for Jump/Branch Adder
	wire [7:0] OFFSET;
	
	//Connections for flow control combinational unit
	reg JUMP;
	reg BEQ,BNE;

	//Connections for flow control MUX
	wire flowSelect;

	//Current OPCODE stored in CPU
	wire [7:0] OPCODE;


	//Instantiation of CPU modules
	data_memory my_datamem(CLK,RESET,READ,WRITE,ADDRESS,WRITEDATA,READDATA,BUSYWAIT);

	REG_FILE my_reg(DATAmuxOut, REGOUT1, REGOUT2, WRITEREG, READREG1, READREG2, write_enable_combined, CLK, RESET);

	InstructionSplitter splitter(INSTRUCTION, OPCODE, IMMEDIATE, READREG2, READREG1, WRITEREG, OFFSET);

	ALU my_alu(REGOUT1, OPERAND2, ALUOP, ALURESULT, ZERO);
	
	twosComplement my_twosComp(REGOUT2, negatedOp);
	
	Multiplexer_2x1 negationMUX(REGOUT2, negatedOp, signSelect, registerOp);
	
	Multiplexer_2x1 immediateMUX(IMMEDIATE,registerOp,regSelect, OPERAND2);

	pcAdder my_pcAdder(PC, PCplus4);
	
	ProgramCounter pc(CLK, RESET, PC, OFFSET, JUMP, BEQ,BNE, ZERO,BUSYWAIT);
	
	flowControl my_flowControl(JUMP, BEQ,BNE, ZERO, flowSelect);
	
	// mux for decide ALU resul or the data mem data to go to reg file
	Multiplexer_2x1 Mux_dataMem (ALURESULT,READDATA,DATASelect,DATAmuxOut);
	
	
	//Decoding the instruction
	always @ (OPCODE)
	begin
			//Mapping the OP-CODE section of the instruction to OPCODE

		case (OPCODE)
		
			//loadi instruction
			8'b00000000:	begin
								ALUOP = 3'b000;			//Set ALU to forward
								regSelect = 1'b0;		//Set MUX to select immediate value
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end
		
			//mov instruction
			8'b00000001:	begin
								ALUOP = 3'b001;			//Set ALU to FORWARD
								regSelect = 1'b1;		//Set MUX to select register input
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end
			
			//add instruction
			8'b00000010:	begin
								ALUOP = 3'b001;			//Set ALU to ADD
								regSelect = 1'b1;		//Set MUX to select register input
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end	
		
			//sub instruction
			8'b00000011:	begin
								ALUOP = 3'b001;			//Set ALU to ADD
								regSelect = 1'b1;		//Set MUX to select register input
								signSelect = 1'b1;		//Set sign select MUX to negative sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end

			//and instruction
			8'b00000100:	begin
								ALUOP = 3'b010;			//Set ALU to AND
								regSelect = 1'b1;		//Set MUX to select register input
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end
							
			//or instruction
			8'b00000101:	begin
								ALUOP = 3'b011;			//Set ALU to OR
								regSelect = 1'b1;		//Set MUX to select register input
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end
			
			//j instruction
			8'b00000110:	begin
								ALUOP = 3'b000; //xxx
								regSelect = 1'b0; //x
								signSelect = 1'b0; //x
								WRITEENABLE = 1'b0; 
								JUMP = 1'b1;			//Set JUMP control signal to 1
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b0;		//Disable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end
			
			//beq instruction
			8'b00000111:	begin
								ALUOP = 3'b001;			//Set ALU to ADD
								regSelect = 1'b1;		//Set MUX to select register input
								signSelect = 1'b1;		//Set sign select MUX to negative sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b1;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b0;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end

			//mult instruction
			8'b00001000:	begin
								ALUOP = 3'b100;			//Set ALU to ADD
								regSelect = 1'b1;		//Set MUX to select register input
								signSelect = 1'b0;		//Set sign select MUX to negative sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end

			//bne instruction
			8'b00001001:	begin
								ALUOP = 3'b001;			//Set ALU to ADD
								regSelect = 1'b1;		//Set MUX to select register input
								signSelect = 1'b1;		//Set sign select MUX to negative sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b1;
								WRITEENABLE = 1'b0;		//Disable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end

			//right rotation (ror) instruction
			8'b00001010:	begin
								ALUOP = 3'b111;			//Set ALU to arithmatic shift right
								regSelect = 1'b0;		//Set MUX to select register inputs
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end

			//arithmatic shift right(sra) instruction
			8'b00001011:	begin
								ALUOP = 3'b110;			//Set ALU to arithmatic shift right
								regSelect = 1'b0;		//Set MUX to select register inputs
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end

			//left shift(sll) instruction
			8'b00001100:	begin
								ALUOP = 3'b101;			//Set ALU to shift
								regSelect = 1'b0;		//Set MUX to select register inputs
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end

			//right shift(srl) instruction
			8'b00001101:	begin
								ALUOP = 3'b101;			//Set ALU to shift 
								regSelect = 1'b0;		//Set MUX to select register inputs
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b0;
								DATASelect = 1'b0;
							end
			
			//lwd 
			8'b00001110:	begin
								ALUOP = 3'b000;			//Set ALU to Forward
								regSelect = 1'b1;		//Set MUX to select register inputs
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b1;
								WRITE = 1'b0;
								DATASelect = 1'b1;
							end

			//lwi
			8'b00001111:	begin
								ALUOP = 3'b000;			//Set ALU to Forward 
								regSelect = 1'b0;		//Set MUX to select register inputs
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b1;		//Enable writing to register
								READ = 1'b1;
								WRITE = 1'b0;
								DATASelect = 1'b1;
							end

			//swd
			8'b00010000:	begin
								ALUOP = 3'b000;			//Set ALU to Forward 
								regSelect = 1'b1;		//Set MUX to select register inputs
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b0;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b1;
								DATASelect = 1'b0;  //x
							end

			//swi
			8'b00010001:	begin
								ALUOP = 3'b000;			//Set ALU to Forward
								regSelect = 1'b0;		//Set MUX to select register inputs
								signSelect = 1'b0;		//Set sign select MUX to positive sign
								JUMP = 1'b0;			//Set JUMP control signal to zero
								BEQ = 1'b0;			//Set BRANCH control signal to zero
								BNE = 1'b0;
								WRITEENABLE = 1'b0;		//Enable writing to register
								READ = 1'b0;
								WRITE = 1'b1;
								DATASelect = 1'b0;  //x
							end
			
			

		endcase
	end
	
endmodule


module ProgramCounter (
    input CLK,
    input RESET,
	output reg [31:0] pc,
	input signed [7:0] OFFSET,
    input JUMP,
    input BEQ,
    input BNE,
    input ZERO,
	input BUSYWAIT
	
    
    
);
    // Internal wires
    wire [31:0] pcNext, pcPlus4, TARGET;
    wire isTarget;

    // Calculate if branching should occur
    assign isTarget = (BEQ && ZERO) || (BNE && !ZERO) || JUMP;

    // MUX to select between pcPlus4 and TARGET
    Mux_2x1 pcMux (pcPlus4, TARGET, isTarget, pcNext);

    // Update the PC at each positive clock edge
    // Update the PC at each positive clock edge
    always @(posedge CLK or posedge RESET) begin
        if (RESET) begin
            pc <= #1 0;
        end else if (BUSYWAIT == 1'b0) begin
            pc <= #1 pcNext;
        end
    end

	

    // Calculate pc + 4 value whenever pc changes
    assign #1 pcPlus4 = pc + 4;

    // Calculate target address based on the offset
    assign #2 TARGET = (pc + 4) + {{22{OFFSET[7]}}, OFFSET, 2'b00};
endmodule

module Mux_2x1 (I0, I1, sel, Y);
  //port declaration
  input [31:0] I0, I1; //8 bit inputs
  input sel; //1 bit selector
  output reg [31:0] Y; //8 bit output

  //Modify Y, whenever inputs change
  always @(I0, I1, sel) begin
    case (sel)
      1'b0: Y = I0;
      1'b1: Y = I1; 
    endcase
    
  end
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

module muxForJumpBrach(IN1, IN2, SELECT, OUT);

	//Input and output port declaration
	input [31:0] IN1, IN2;
	input SELECT;
	output reg [31:0] OUT;
	
	//MUX should update output value upon change of any of the inputs
	always @ (IN1, IN2, SELECT)
	begin
		if (SELECT == 1'b1)		//If SELECT is HIGH, switch to 2nd input
		begin
			OUT = IN2;
		end
		else					//If SELECT is LOW, switch to 1st input
		begin
			OUT = IN1;
		end
	end

endmodule

module pcAdder(PC, PCplus4);
	
	//Declaration of input and output ports
	input [31:0] PC;
	output [31:0] PCplus4;

	//Assign PC+4 value to the output after 1 time unit delay
	assign #1 PCplus4 = PC + 4;
	
endmodule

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

module flowControl (
  input JUMP, BEQ,BNE, ZERO,
  output reg OUT
);

  // Combinational logic to determine the value of OUT
  always @(*) begin
    if (JUMP) begin
      OUT = 1'b1; // If JUMP is high, set OUT to 1
    end else begin
      OUT = (BEQ & BNE & ZERO); // If not JUMP, set OUT based on BRANCH and ZERO
    end
  end

endmodule



