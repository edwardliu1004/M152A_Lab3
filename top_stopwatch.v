
`timescale 1ns / 1ps
module top_stopwatch(
    input wire clk,
    input wire btn_reset,
    input wire btn_pause,
    input wire sw_adj,
    input wire sw_sel,
    output wire [6:0] seg,
    output wire [3:0] an
);

    wire clk_1Hz;
    wire clk_2Hz;
    wire clk_fast;
    wire clk_blink;

    //debounced signals
    wire reset_db;
    wire pause_db;
    wire adj_db;
    wire sel_db;

    //stopwatch digits
    wire [3:0] sec_ones;
    wire [3:0] sec_tens;
    wire [3:0] min_ones;
    wire [3:0] min_tens;
    wire carry_min;

    reg paused;
    wire count_enable;

    clock_gen CLOCKS(.clk_100MHz(clk), .rst(reset_db), .clk_1Hz(clk_1Hz), .clk_2Hz(clk_2Hz), .clk_fast(clk_fast), .clk_blink(clk_blink));

    debouncer DB_RESET (.clk(clk), .noisy(btn_reset), .clean(reset_db));
    debouncer DB_PAUSE (.clk(clk), .noisy(btn_pause), .clean(pause_db));
    debouncer DB_ADJ   (.clk(clk), .noisy(sw_adj),    .clean(adj_db));
    debouncer DB_SEL   (.clk(clk), .noisy(sw_sel),    .clean(sel_db));

    wire pause_edge;
    reg pause_db_r1, pause_db_r2, pause_db_r3;

    // Synchronize pause_db into clk_fast domain
    always @(posedge clk_fast) begin
        pause_db_r1 <= pause_db;
        pause_db_r2 <= pause_db_r1;
        pause_db_r3 <= pause_db_r2;
    end

    // Detect rising edge
    assign pause_edge = pause_db_r2 & ~pause_db_r3;

    always @(posedge clk_fast or posedge reset_db) begin
        if (reset_db)
            paused <= 1'b0;
        else if (pause_edge)
            paused <= ~paused;
    end

    assign count_enable = (~paused) & (~adj_db);

    counter_sec SEC (
        .clk((adj_db && sel_db) ? clk_2Hz : clk_1Hz), // adjust seconds if selected
        .enable(count_enable || (adj_db && sel_db)),
        .reset(reset_db),
        .sec_ones(sec_ones),
        .sec_tens(sec_tens),
        .carry_min(carry_min)
    );

    counter_min MIN (
        .clk((adj_db && ~sel_db) ? clk_2Hz : carry_min), // adjust minutes if selected
        .enable(count_enable || (adj_db && ~sel_db)),
        .reset(reset_db),
        .min_ones(min_ones),
        .min_tens(min_tens)
    );

    seven_seg_mux DISP (
        .clk_fast(clk_fast),
        .clk_blink(clk_blink),
        .adj_mode(adj_db),
        .sel(sel_db),
        .min_tens(min_tens),
        .min_ones(min_ones),
        .sec_tens(sec_tens),
        .sec_ones(sec_ones),
        .seg(seg),
        .an(an)
    );

endmodule