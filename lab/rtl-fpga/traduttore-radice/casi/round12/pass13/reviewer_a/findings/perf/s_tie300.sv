module s_tie300_u(input clk, rst_n, sft, input [7:0] d, output reg [7:0] q); wire on = 1; reg [7:0] z; always @(posedge clk or posedge on) if (on) z <= 3; else z <= d; always @(posedge clk) q <= z + d; endmodule
module s_tie300(input clk, rst_n, sft, input [7:0] d, output [7:0] y); wire [7:0] c [0:300]; assign c[0] = d; assign y = c[300];
  genvar g; generate for (g = 0; g < 300; g = g + 1) begin : l s_tie300_u u(clk, rst_n, sft, c[g], c[g+1]); end endgenerate
endmodule
