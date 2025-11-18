`timescale 1ns / 1ps
module seven_seg_mux (
    input clk_fast,
    input clk_blink, 
    input adj_mode, 
    input sel,
    input [3:0] min_tens, 
    input [3:0] min_ones,
    input [3:0] sec_tens, 
    input [3:0] sec_ones,
    output reg [6:0] seg,
    output reg [3:0] an 
);

    reg [1:0] digit_sel;
    reg blink_state;
    reg [3:0] curr_value;
    reg [3:0] anode_enable;
    reg blink_active;

    always @(posedge clk_fast) begin
        digit_sel <= digit_sel + 1;
    end

    always @(posedge clk_blink) begin
        blink_state <= ~blink_state;
    end

    always @(*) begin
        case (digit_sel)
            2'd0: begin curr_value = sec_ones; anode_enable = 4'b1110; end
            2'd1: begin curr_value = sec_tens; anode_enable = 4'b1101; end
            2'd2: begin curr_value = min_ones; anode_enable = 4'b1011; end
            2'd3: begin curr_value = min_tens; anode_enable = 4'b0111; end
            default: begin curr_value = 4'd0; anode_enable = 4'b1111; end
        endcase
    end

    always @(*) begin
        if (adj_mode) begin
            if (sel == 1'b1)
                blink_active = (digit_sel <= 1);
            else 
                blink_active = (digit_sel >= 2);
        end else
            blink_active = 1'b0;
    end

    always @(*) begin
        if (blink_active && adj_mode && blink_state)
            an = 4'b1111;
        else 
            an = anode_enable;
    end

    always @(*) begin
        case (curr_value) 
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111; // blank
        endcase   
    end

endmodule