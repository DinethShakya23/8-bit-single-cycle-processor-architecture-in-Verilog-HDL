`timescale 1ns/100ps

module REG_FILE(IN,OUT1,OUT2,INADDRESS,OUT1ADDRESS,OUT2ADDRESS, WRITE, CLK, RESET);
    //port declaration
    input signed [7:0] IN;  //8 bit Data to be written to WRITEREG register address
    
    input [2:0] INADDRESS,  // Address of the register to which data should be written
            OUT2ADDRESS,    
            OUT1ADDRESS;    // Addresses of registers to be read  

    input CLK, RESET, WRITE;   // Clock, Reset, Write control signals

    output signed [7:0] OUT1, OUT2; // Values stored in the registers specified by OUT1ADDRESS and OUT2ADDRESS

    // Declaration of register array
    reg signed [7:0]registers [7:0];

    // At each positive clock edge
    always @(posedge CLK) begin
        // If RESET is high, clear all registers
        if (RESET) begin
            #1
            for (integer i = 0; i < 8; i = i + 1) begin
                registers[i] = 8'd0; // Clear each register
            end
        end

        // Write data to the register specified by INADDRESS when WRITE is high
        if (WRITE) begin
            #1
            registers[INADDRESS] = IN; // Write data to the specified register
        end
    end

    
    // Registers identified by OUT1ADDRESS and OUT2ADDRESS should be read asynchronously
    
    //Method 1
    /*
    always @(OUT1ADDRESS, OUT2ADDRESS, registers[OUT1ADDRESS], registers[OUT2ADDRESS]) begin
        #2
        //Get the output values from the input addresses(for reading)
        OUT1 = registers[OUT1ADDRESS];
        OUT2 = registers[OUT2ADDRESS];
    end
    */

    //Method 2
    assign #2 OUT1 = registers[OUT1ADDRESS];
    assign #2 OUT2 = registers[OUT2ADDRESS];
    
     initial
    begin
        //monitor changes in reg file content and print (used to check whether the CPU is running properly)
        #5;
		$display("\n\t\t\t==================================================");
        $display("\t\t\t Change of Register Content Starting from Time #5");
        $display("\t\t\t==================================================\n");
        $display("\t\ttime\treg0\treg1\treg2\treg3\treg4\treg5\treg6\treg7");
        $display("\t\t-----------------------------------------------------------------");
		$monitor($time, "\t%d\t%d\t%d\t%d\t%d\t%d\t%d\t%d", registers[0], registers[1], registers[2], registers[3], registers[4], registers[5], registers[6], registers[7]);
    end

    initial
    begin
        $dumpfile("cpu_wavedata.vcd");
        for(integer i=0;i<8;i++)
            $dumpvars(1,registers[i]);
    end

endmodule