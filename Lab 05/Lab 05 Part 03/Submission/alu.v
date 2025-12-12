module alu(DATA1,DATA2,RESULT,SELECT);
    input [7:0] DATA1,DATA2;
    input [2:0] SELECT;
    output reg [7:0] RESULT;
    wire [7:0] TEMP [3:0];
    
    parameter Forward = 3'b000,
              Add = 3'b001,
              And = 3'b010,
              Or = 3'b011;

    //instantiate the subunits
    forwardUnit forward_Unit(DATA2,TEMP[0]);
    addUnit add_Unit(DATA1,DATA2,TEMP[1]);
    andUnit and_Unit(DATA1,DATA2,TEMP[2]);
    orUnit or_Unit(DATA1,DATA2,TEMP[3]);

    always @(TEMP[0],TEMP[1],TEMP[2],TEMP[3]) 
    begin
    case(SELECT)
        Forward : RESULT = TEMP[0];
        Add : RESULT = TEMP[1];
        And : RESULT = TEMP[2];
        Or : RESULT = TEMP[3];
    endcase
    end
    
endmodule

module andUnit(DATA1,DATA2,AND_RESULT);
    input [7:0] DATA1,DATA2;
    output [7:0] AND_RESULT;
    assign #1 AND_RESULT = DATA1 & DATA2;
endmodule

module addUnit(DATA1,DATA2,ADD_RESULT);
    input [7:0] DATA1,DATA2;
    output [7:0] ADD_RESULT;
    assign #2 ADD_RESULT = DATA1 + DATA2;
endmodule

module forwardUnit(DATA2,FORWARD_RESULT);
    input [7:0] DATA2;
    output [7:0] FORWARD_RESULT;
    assign #1 FORWARD_RESULT = DATA2;
endmodule

module orUnit(DATA1,DATA2,OR_RESULT);
    input [7:0] DATA1,DATA2;
    output [7:0] OR_RESULT;
    assign #1 OR_RESULT = DATA1 | DATA2;
endmodule