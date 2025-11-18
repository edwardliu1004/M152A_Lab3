`timescale 1ns / 1ps

module counter_min (
    input clk, 
    input enable, 
    input reset,
    output reg [3:0] min_ones,
    output reg [3:0] min_tens
);
    reg [5:0] count;
    always @(posedge clk or posedge reset) begin
        if(reset) begin
            count <= 0;
        end else if (enable) begin
            if (count == 59)
                count <= 0;
            else 
                count <= count + 1;
        end
    end

    //split into digits
    always @(*) begin
        min_tens = count / 10;
        min_ones = count % 10;
    end    

endmodule