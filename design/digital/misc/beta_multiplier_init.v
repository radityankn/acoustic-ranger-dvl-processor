`timescale 1ns/1ps

module beta_multiplier_init (
    input CLK_I,
    input RST_I,
    output reg beta_multiplier_init
);

    reg [14:0] delay_timer;
    reg latch_off;

    always @(posedge CLK_I) begin
        if (RST_I == 1'b1) begin
            delay_timer <= 15'd0;
            beta_multiplier_init <= 1'b0;
            latch_off <= 1'b0;
        end
        else if (latch_off == 1'b0) begin
            if (delay_timer > 15'd6384) begin
                beta_multiplier_init <= 1'b1;
                delay_timer <= delay_timer + 15'd1;
                latch_off <= 1'b0;
            end
            else if (delay_timer == 15'b111111111111111)
                beta_multiplier_init <= 1'b0;
                latch_off <= 1'b1;
        end
        else begin
            // nothing
        end
    end

endmodule