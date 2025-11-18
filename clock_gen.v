
`timescale 1ns / 1ps
module clock_gen (
    input clk_100MHz, 
    input rst, 
    output clk_1Hz,
    output clk_2Hz,
    output clk_fast,
    output clk_blink
);

    localparam BASE_SPEED = 100_000_000;
    localparam FREQ_1HZ = 1;
    localparam FREQ_2HZ = 2;
    localparam FREQ_FAST = 256;
    localparam FREQ_BLINK = 8;

    //instantiate clockDivider modules for the 4 clocks
    clock_divider #(.BASE_SPEED(BASE_SPEED)) DIV_1HZ (.clk(clk_100MHz), .rst(rst), .speed(FREQ_1HZ), .outClk(clk_1Hz));
    clock_divider #(.BASE_SPEED(BASE_SPEED)) DIV_2HZ (.clk(clk_100MHz), .rst(rst), .speed(FREQ_2HZ), .outClk(clk_2Hz));
    clock_divider #(.BASE_SPEED(BASE_SPEED)) DIV_FAST (.clk(clk_100MHz), .rst(rst), .speed(FREQ_FAST), .outClk(clk_fast));
    clock_divider #(.BASE_SPEED(BASE_SPEED)) DIV_BLINK (.clk(clk_100MHz), .rst(rst), .speed(FREQ_BLINK), .outClk(clk_blink));

endmodule