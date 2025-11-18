`timescale 1ns / 1ps

module counter_sec (
    input clk,
    input enable,
    input reset,
    output reg [3:0] sec_ones,
    output reg [3:0] sec_tens,
    output wire carry_min //when seconds roll over
);

    reg [5:0] count;
    reg [5:0] prev_count = 0;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            count <= 0;
            prev_count <= 0;
        end else if (enable) begin
            prev_count <= count;
            if (count == 59)
                count <= 0;
            else 
                count <= count + 1;
        end
    end 

    assign carry_min = (prev_count == 59 && count == 0);

    //split into digits  
    always @(*) begin
        sec_tens = count / 10;
        sec_ones = count % 10;
    end     

endmodule