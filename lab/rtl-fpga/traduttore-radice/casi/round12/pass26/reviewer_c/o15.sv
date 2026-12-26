module o15(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
always_ff @(posedge clk) begin : blk logic [7:0] t; t = a; for (int i = 0; i < 4; i++) begin : lp if (t[i]) disable lp; t = t + 1; end q <= t; end
assign r = u14.h; o14x u14(clk, b, s);
endmodule
module o14x(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] h; always_ff @(posedge clk) h <= a; assign y = h; endmodule
module o15t(input clk, input [7:0] a, b, output logic [7:0] q, r, s); o15 z(.*); endmodule
