`timescale 1ns / 1ps
module debouncer (
    input  wire clk,     // System clock (e.g., 100 MHz on Basys3)
    input  wire noisy,   // Raw, noisy button input
    output reg  clean    // Debounced output pulse or level
);

    localparam integer DIV_BITS = 8;  

    // -------------------------------------------------------------------------
    // Clock divider for debounce sampling rate
    // -------------------------------------------------------------------------
    reg [DIV_BITS:0] clk_div;
    reg clk_en, clk_en_d;

    always @(posedge clk) begin
        clk_div <= clk_div + 1;
        clk_en  <= clk_div[DIV_BITS];
        clk_en_d <= clk_en;
    end

    // -------------------------------------------------------------------------
    // Shift register to store recent samples of the noisy input
    // -------------------------------------------------------------------------
    reg [2:0] shift_reg;
    reg clean_d;

    always @(posedge clk) begin
        if (clk_en) begin
            shift_reg <= {shift_reg[1:0], noisy};
        end
    end

    // -------------------------------------------------------------------------
    // Debounce logic
    // Output goes high only when stable rising edge is detected
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (clk_en_d) begin
            clean_d <= clean;
            // Detect a rising edge in stable input
            if (shift_reg == 3'b011 && !clean_d)
                clean <= 1'b1;
            else if (shift_reg == 3'b000)
                clean <= 1'b0;
        end
    end

endmodule
