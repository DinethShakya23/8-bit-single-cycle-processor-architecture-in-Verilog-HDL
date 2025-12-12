`timescale 1ns/100ps
module icache (

    input clk, rst,
    output reg bsywait,
    output reg [31:0] instr, // 32-bit instruction fetched from the cache. The fetched instruction is sent to the CPU for execution.
    input [31:0] program_counter, //receives the program counter (PC) value from the CPU. The program counter specifies the address of the instruction that needs to be fetched.
    input mem_bsywait, 
    output reg mem_read,    //set to 1 when the cache needs to read data from the main memory.
    input [127:0] mem_readdata,
    output reg [5:0] mem_address
    );
    

    // Instruction Cache 
    reg [127:0] cacheData[7:0];  // 8 lines of cache, each storing 128-bit data
    reg [2:0] cacheTags[7:0];    // 8 tags for cache lines, each 3 bits wide 
    reg cacheValidBits[7:0];     // 8 valid bits, one for each cache line, indicating if the data is valid


    
    wire [2:0] idx;
    wire [2:0] tg;    // The tag is used to identify which block of memory is currently stored in a cache line.
    wire [1:0] off;   

    // divied address in to segments
    assign idx = program_counter[6:4];
    assign tg = program_counter[9:7];
    assign off = program_counter[3:2]; //pc is increasing by multiple of 4 Therefore, last bit in pc is always 0. therefore we select second last bit

    // data for a block
    wire [127:0] blk_data;   //data block fetched from the cache line
    wire [2:0] blk_tag;      // the tag portion of the address stored in the cache line.
    wire is_valid;
    wire is_hit;
    reg tagMatch;

    // indexing 
    // Assign block tag, data, and validity bit from cache arrays with a delay of 1 time unit
    assign #1 blk_tag = cacheTags[idx];
    assign #1 blk_data = cacheData[idx];
    assign #1 is_valid = cacheValidBits[idx];

    always @(blk_tag, tg) begin
    // Calculate tag match bit with a delay of 0.9 time units
        if (tg == blk_tag)
            tagMatch <=  1'b1;
        else
            tagMatch <=  1'b0;
    end
    assign #0.9 is_hit = tagMatch & is_valid;

    always @(*) begin
        #1
        if (off == 2'b00) begin
            instr = cacheData[idx][31:0];   // Selects the first 32 bits from the block at given index
        end else if (off == 2'b01) begin
            instr = cacheData[idx][63:32];  // Selects the second 32 bits at given index
        end else if (off == 2'b10) begin
            instr = cacheData[idx][95:64];  // Selects the third 32 bits at given index
        end else if (off == 2'b11) begin
            instr = cacheData[idx][127:96]; // Selects the fourth 32 bits at given index
        end
    end


    always @(*) begin
        if(is_hit) begin
            bsywait = 0;
        end else begin
            bsywait = 1;
        end
    end


    parameter IDLE_STATE = 1'b0, READ_STATE = 1'b1;
    reg curr_state, next_state;

    // Combinational next state logic
    always @(*)
    begin
        case (curr_state)
            IDLE_STATE: begin
                if(!is_hit)
                    next_state = READ_STATE;
                else
                    next_state = IDLE_STATE;
            end
            READ_STATE: begin
                if (!mem_bsywait)
                    next_state = IDLE_STATE;
                else    
                    next_state = READ_STATE;  //if memory is busy then should stay in the same state(read state)
            end
        endcase
    end

    // Combinational output logic
    always @(*)
    begin
        case(curr_state)
            IDLE_STATE: begin
                mem_read = 0;
                mem_address = 6'dx;
                bsywait = 0;
            end
         
            READ_STATE: begin
                mem_read = 1;
                mem_address = {tg, idx};//Each cache line holds a block of data from the main memory.  
                                        //program counter tag uses because it uniquely identifies the block of memory that should be cached.
                                        //It combines the tag and index parts of the address to form a unique identifier for a cache line.
                bsywait = 1;

                #1 if(!mem_bsywait) 
                begin
                    cacheTags[idx] = tg;            //This assigns the tag value retrieved from memory to the cache.
                    cacheData[idx] = mem_readdata;  //fetching the block 
                    cacheValidBits[idx] = 1;
                end
            end     
        endcase
    end

    // logic change with reset
    integer i;
    always @(posedge clk or posedge rst)
    begin
        if(rst) begin
            curr_state <= IDLE_STATE;
            for(i = 0; i < 8; i = i + 1) begin
                cacheValidBits[i] = 0;
            end
        end else begin
            curr_state <= next_state;
        end
    end

    initial begin 
        $dumpfile("cpu_wavedata.vcd");
        for(i = 0; i < 8; i = i + 1)
            $dumpvars(1, cacheData[i]);
    end
endmodule
