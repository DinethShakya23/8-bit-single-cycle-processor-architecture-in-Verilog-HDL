//LAB 05 Part 02
//Group No. :- 18



// module discreption
module REG_FILE(IN,OUT1,OUT2,INADDRESS,OUT1ADDRESS,OUT2ADDRESS, WRITE, CLK, RESET);

    input [7:0] IN;                                     // input data that should written on the register
	input [2:0] INADDRESS, OUT1ADDRESS, OUT2ADDRESS;    // INADDRESS-address of the register to written
                                                        // OUT1ADDRESS-address of the register 1 to read from
                                                        // OUT2ADDRESS-address of the register 2 to read from
    input CLK,RESET,WRITE;                              // CLK-clock signal
                                                        //Reset-reset signal
                                                        //WRITE-Write enable signal

    output reg [7:0] OUT1, OUT2;                        //OUT1-output data from register 1
                                                        //OUT2-output data from register 2

    integer i;          // declaring type of the i for for loop

    reg [7:0] registers [7:0];   // Internal register array to store 8 registers

    // Synchronous Write Operation
    always @(posedge CLK) begin // Combinational logic to check for write enable and reset
        if (RESET) begin        // whent RESET is high put 0 for all registers
            for (i = 0; i < 8; i = i + 1) begin
                registers[i] <= 0;
            end
        end else if (WRITE) begin // Write the input data to the specified register with a delay
                                  // This delay is for to make sure the write operation is complete before the next read.
            #1 registers[INADDRESS] <= IN; // Write with a delay of 1 time unit
        end
    end
   // Asynchronous Read Operation
   // * tells the Verilog compiler to automatically include all signals used within the block in the sensitivity list.
    always @(*) begin
        #2 OUT1 <= registers[OUT1ADDRESS]; // Read with a delay of 2 time units
        #2 OUT2 <= registers[OUT2ADDRESS]; 
        //This delay emake sure the data is stable after the write operation completes.
    end	



endmodule