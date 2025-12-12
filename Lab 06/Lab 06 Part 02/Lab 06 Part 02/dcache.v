`timescale 1ns/100ps

module dcache (
    input wire clk, rst,

    //from CPU
    input wire rd, wr,
    input wire [7:0] addr, write_data,
    output reg [7:0] read_data,
    output reg busywait,

    //from memory
    output reg mem_read, mem_write,
    output reg [5:0] mem_addr,
    output reg [31:0] mem_write_data,
    input wire [31:0] mem_read_data,
    input wire mem_busywait
);

    // Cache Arrays
    reg [31:0] dataArray [7:0];    // Declare an array of 32-bit registers, with 8 elements, to store data.
    reg [2:0] tagArray [7:0];      // Declare an array of 3-bit registers, with 8 elements, to store tags.
    reg validArray [7:0];          // Declare an array of single-bit registers, with 8 elements, to indicate validity.
    reg dirtyArray [7:0];          // Declare an array of single-bit registers, with 8 elements, to indicate if the data is dirty.

    // Address is divided in to several parts
    wire [2:0] cache_index;        // Declare a 3-bit wire to represent the index of the cache. 
    wire [2:0] tagArray_val;       // Declare a 3-bit wire to represent the tag value 
    wire [1:0] cache_offset;       // Declare a 2-bit wire to represent the offset 

    //assign corresponding part of the address to all parts 
    assign cache_index = addr[4:2];
    assign tagArray_val = addr[7:5];
    assign cache_offset = addr[1:0];

    // Cache Controller FSM states
    parameter IDLE = 3'b000, MEM_RD = 3'b001, MEM_WR = 3'b010;
    reg [2:0] state, next_state;

    // Internal signals
    reg [31:0] cache_blockData;
    reg [2:0] cache_blockTag;
    reg valid,dirty,hit,tag_match;

    // Combinational logic for tag comparison and checking hit or not
    always @ (*)
    begin
        // getting corresponding cache values
        #1 
        cache_blockTag = tagArray[cache_index];
        cache_blockData = dataArray[cache_index];
        valid  = validArray[cache_index];
        dirty   = dirtyArray[cache_index];
    end

    // cache tag comparison with the address tag 
    always @(*) begin
        if (cache_blockTag == tagArray_val)
            tag_match = 1'b1;
        else
            tag_match = 1'b0;
    end

    // cache hit logic
    always @(*) begin
        if (valid && tag_match)
            hit = #0.9 1'b1;
        else
            hit = 1'b0;
    end

    // Busywait logic
    always @(*) begin
        busywait = (hit && (rd || wr)) ? 0 :
                (rd || wr) ? 1 :
                0;
    end

    // Write hit logic
    always @(posedge clk) begin
        if (hit && wr) begin
            // writing data to cache that corresponds to the cache index and the byte that refering to
            if (cache_offset == 2'b00) 
                dataArray[cache_index][7:0] = write_data;
            else if (cache_offset == 2'b01)
                dataArray[cache_index][15:8] = write_data;
            else if (cache_offset == 2'b10) 
                dataArray[cache_index][23:16] = write_data;
            else if (cache_offset == 2'b11)
                dataArray[cache_index][31:24] = write_data;
            else
                dataArray[cache_index] = 32'h0; 
            // not writen to the memory. therefore dirty bit in enabled
            dirtyArray[cache_index] = 1;
        end
    end

    // using offset we determines the specific byte within a block
    // Cache size is 32 Bytes.  
    // Use a block-size of 4 Bytes 
    // Therefore, cache can hold eight data blocks.
    always @(*) begin
        if (cache_offset == 2'b00)
            read_data = dataArray[cache_index][7:0];
        else if (cache_offset == 2'b01)
            read_data = dataArray[cache_index][15:8];
        else if (cache_offset == 2'b10)
            read_data = dataArray[cache_index][23:16];
        else if (cache_offset == 2'b11)
            read_data = dataArray[cache_index][31:24];
        else
            read_data = 8'h0; // Default case for synthesis
    end

    // FSM state transition logic
    always @(*) begin
        case (state)
            IDLE: begin
                
                if ((rd || wr) && !dirty && !hit)
                    //If there is no read or write request, the cache should remain in the IDLE state because there is no need to fetch or update data.
                    //should go to memory
                    //The data needs to be fetched from the main memory because the cache not hit.
                    next_state = MEM_RD;
                else if ((rd || wr) && dirty && !hit)
                    //if this is dirty, need to write to the memory
                    next_state = MEM_WR;
                else
                    //in the case of hit, no need to go to the memory
                    next_state = IDLE;
            end
            MEM_RD: begin
                if (!mem_busywait)
                    //the cache controller change from the MEM_RD state back to the IDLE state.
                    next_state = IDLE;
                else
                    //when mem_busywait is enable that indicates that the memory read operation is still ongoing.
                    //Therefore, should remain in the MEM_RD state until the memory read is complete.
                    next_state = MEM_RD;
            end
            MEM_WR: begin
                if (mem_busywait)
                    //should remain in the MEM_WR state until the memory write is complete.
                    next_state = MEM_WR;
                else   
                    begin 
                        if (valid && !tag_match)
                            //cache content may have been replaced in the meantime
                            //In this case, the controller changes to MEM_RD to fetch potentially updated data from memory.
                            next_state = MEM_RD;
                        else
                            //change back to IDLE to handle this case
                            next_state = IDLE;
                    end
            end
            default: next_state = IDLE;
        endcase
    end

    always @(posedge clk)
    begin
        if(rst)
        begin
            busywait = 1'b0;
            for (integer i=0;i<8; i=i+1) // all registers relevent to cache are reset
                begin
                    dataArray[i] = 0;
                    validArray[i] = 0;
                    dirtyArray[i] = 0;
                end
        end
    end

    // state change with the reset
    always @ (posedge clk)
    begin
        if (!rst)
            state = next_state;
        else
            state = IDLE;
    end

    // FSM output logic
    reg memRead_bit;
    reg idleState_bit;

    always @(*) begin
        case (state)
            IDLE: begin
                idleState_bit =1 ;
                
            end
            MEM_RD: begin
                mem_read = 1;
                mem_write = 0;
                mem_addr = {tagArray_val, cache_index}; //read from this block address. combines the tag and the index 
                mem_write_data = 32'dx; 
                busywait = 1;
                #1
                memRead_bit = 1; 
            end
            MEM_WR: begin
                mem_read = 0;
                mem_write = 1;
                mem_addr = {cache_blockTag, cache_index};
                mem_write_data = dataArray[cache_index];
                busywait = 1; 
                if (!mem_busywait)
                    dirtyArray[cache_index] = 0; //implies that after the memory operation completes, the cache line is no longer marked as dirty
                    validArray[cache_index] = 1; //meaning it holds the correct and up-to-date data from memory.
            end
        endcase
    end

    always @(*) begin
        if(idleState_bit) begin
            mem_read = 0;
            mem_write = 0;
            mem_addr = 8'dx;
            mem_write_data = 8'dx;
            busywait = 0;
        end
        idleState_bit = 0;
    end

    always @(*) begin
        if(memRead_bit) begin
            if (!mem_busywait) begin
                    // after halting the memory, all the  cache content are updated.
                    dataArray[cache_index] = mem_read_data;
                    validArray[cache_index] = 1;
                    tagArray[cache_index] = tagArray_val;
                    dirtyArray[cache_index] = 0;
                end
        end
        memRead_bit = 0;
    end


    // Initial block for simulation waveform dump
    initial begin
        $dumpfile("my_cache_controller.vcd");
        for (integer i = 0; i < 8; i = i + 1)
            $dumpvars(1, dataArray[i]);
    end

endmodule
