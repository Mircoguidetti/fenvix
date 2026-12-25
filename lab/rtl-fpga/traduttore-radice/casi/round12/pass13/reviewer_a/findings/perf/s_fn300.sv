module s_fn300_u(input clk, rst_n, sft, input [7:0] d, output reg [7:0] q); function [7:0] f(input [7:0] x); integer i; begin f = 0; for (i=0;i<8;i=i+1) f[i] = x[7-i]; end endfunction always @* if (sft) t = f(d); else t = d; reg [7:0] t; always @(posedge clk) q <= f(t) + 1; endmodule
module s_fn300(input clk, rst_n, sft, input [7:0] d, output [7:0] y); wire [7:0] c [0:300]; assign c[0] = d; assign y = c[300];
  genvar g; generate for (g = 0; g < 300; g = g + 1) begin : l s_fn300_u u(clk, rst_n, sft, c[g], c[g+1]); end endgenerate
endmodule
