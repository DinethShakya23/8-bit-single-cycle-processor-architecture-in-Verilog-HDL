module reg_file(IN,OUT1,OUT2,INADDRESS,OUT1ADDRESS,OUT2ADDRESS, WRITE, CLK, RESET);
    input [7:0] IN;
    input [2:0] INADDRESS,OUT1ADDRESS,OUT2ADDRESS;
    input WRITE, CLK, RESET;
    output reg [7:0] OUT1,OUT2; 
    
    //declaring the register file
    reg [7:0] registers [7:0];

    always @(*) begin
        OUT1 <= #2 registers[OUT1ADDRESS];
        OUT2 <= #2 registers[OUT2ADDRESS];
    end
    
    always @(posedge CLK)
    begin
        if (RESET) begin
            for (integer count = 0; count < 8; count = count + 1)
                registers[count] <= #1 8'd0; 
        end
        else if(WRITE) begin
          registers[INADDRESS] <= #1 IN;
        end
    end
endmodule