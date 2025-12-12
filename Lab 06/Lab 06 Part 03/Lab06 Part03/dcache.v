
`timescale 1ns/100ps
module dcache (
    input clock, reset,
    output reg busywait,
    input read, write,
    input [7:0] writedata,
    output reg [7:0] readdata,
    input [7:0] address, 
    input mem_busywait,
    output reg mem_read, mem_write,
    output reg [31:0] mem_writedata,
    input [31:0] mem_readdata,
    output reg [5:0] mem_address
    
    
);

    // Cache Memory Definition
    reg [31:0] cache_data[7:0]; // Array of 8 cache blocks, each block containing 4 bytes
    reg [2:0] cache_tag[7:0];   // Tags associated with each cache block
    reg cache_valid[7:0];       // Validity flags for each cache block
    reg cache_dirty[7:0];       // Dirty flags indicating modified data in each cache block


    // Declarations for address decomposition
    wire [2:0] index;
    wire [2:0] tag;
    wire [1:0] offset;

    // Phase 1: Extracting index and tag
    assign index = address[4:2]; // Extract index from bits 4 to 2 of address
    assign tag = address[7:5];   // Extract tag from bits 7 to 5 of address

    // Phase 2: Extracting offset
    assign offset = address[1:0]; // Extract offset from bits 1 to 0 of address


    // Declarations
    wire [31:0] block_data;
    wire [2:0] block_tag;
    wire valid;
    wire dirty;
    reg tagMatch;
    wire hit;

    // Separate Assignments
    assign #1 block_tag = cache_tag[index];       // Assign block_tag from cache_tag array
    assign #1 block_data = cache_data[index];     // Assign block_data from cache_data array
    assign #1 valid = cache_valid[index];         // Assign valid from cache_valid array
    assign #1 dirty = cache_dirty[index];         // Assign dirty from cache_dirty array

    always @* begin
        // Calculate tag match bit with a delay of 0.9 time units
        if (block_tag == tag)
            tagMatch = 1'b1;
        else
            tagMatch = 1'b0;
    end
    assign #0.9 hit = tagMatch & valid;


    always @* begin
        #1; // Delay of 1 time unit
        
        if (offset == 2'b00)
            readdata = cache_data[index][7:0];
        else if (offset == 2'b01)
            readdata = cache_data[index][15:8];
        else if (offset == 2'b10)
            readdata = cache_data[index][23:16];
        else if (offset == 2'b11)
            readdata = cache_data[index][31:24];
    end

    

    always @* begin
        if (hit) begin
            // Cache hit: Execute read or write operation
            if (read || write) begin
                // Perform read or write operation directly from/to cache
                busywait = 0;
            end
        end else begin
            // Cache miss: Interaction with data memory required
            if (read || write) begin
                // Need to fetch data from memory due to cache miss
                busywait = 1;
            end
        end
    end


    //write hit
    always @(posedge clock)
    begin
        if(hit) begin
            if (write) begin
                #1
                if (offset == 2'b00)
                    cache_data[index][7:0] = writedata;
                else if (offset == 2'b01)
                    cache_data[index][15:8] = writedata;
                else if (offset == 2'b10)
                    cache_data[index][23:16] = writedata;
                else if (offset == 2'b11)
                    cache_data[index][31:24] = writedata;

                cache_dirty[index] = 1;
            end
        end
    end

    /* Cache Controller FSM Start */

    parameter IDLE = 3'b000,MEM_READ = 3'b001, MEM_WRITE = 3'b010;
    reg [2:0] state, next_state;

    // combinational next state logic
    always @(*)
    begin
        case (state)
            IDLE:begin
                if((read || write) && !dirty && !hit)
                    next_state = MEM_READ;
                else if ((read || write) && dirty && !hit)
                    next_state = MEM_WRITE;
                else
                    next_state = IDLE;
            end
            MEM_READ:begin
                if (!mem_busywait)
                    next_state = IDLE;
                else    
                    next_state = MEM_READ;
            end
            MEM_WRITE:begin
                if (!mem_busywait)
                    next_state = MEM_READ;
                else    
                    next_state = MEM_WRITE;
            end
            default: next_state = IDLE;
        endcase
    end

    // combinational output logic
    always @(*)
    begin
        case(state)
            IDLE:
            begin
                mem_read = 0;
                mem_write = 0;
                mem_address = 8'dx;
                mem_writedata = 8'dx;
                busywait = 0;
            end
         
            MEM_READ: 
            begin
                mem_read = 1;
                mem_write = 0;
                mem_address = {tag, index};
                mem_writedata = 32'dx;
                busywait = 1;

                #1 if(mem_busywait==0) begin
                    cache_data[index]  = mem_readdata ;
                    cache_valid[index] = 1 ;
                    cache_tag[index] = tag ;
                end
            end

            MEM_WRITE: 
            begin
                mem_read = 0;
                mem_write = 1;
                mem_address = {block_tag, index};
                mem_writedata = cache_data[index];
                busywait = 1; // Cache is waiting for memory write

                if(mem_busywait==0) begin
                    cache_dirty[index] = 0;
                end
            end
            
        endcase
    end

    // sequential logic for state transitioning
	integer i;
    always @(posedge clock or posedge reset)
    begin
        if(reset) begin
            state <= IDLE;
            for(i = 0 ; i<8 ;i = i+1) begin
                cache_dirty[i] <= 0 ;
                cache_valid[i] <= 0 ;
            end
        end
        else begin
            state <= next_state;
        end

    end

    /* Cache Controller FSM End */

    initial
	    begin 
		$dumpfile("cpu_wavedata.vcd");
		for(i=0;i<8;i++)
			$dumpvars(1,cache_data[i]);
           

	    end


endmodule

