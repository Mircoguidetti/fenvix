module r2_reset #(parameter EN=0)(input clk, input rn, input [7:0] a, output [7:0] z, output reg [7:0] y);
 reg r; initial r = 0; always @(*) r = EN ? rn : 1'b1; reg [7:0] q; initial q = 8'h21; always @(posedge clk or negedge r) if (!r) q <= 0; else q <= q + a; assign z = q; always @(posedge clk) y <= q ^ a;
endmodule
