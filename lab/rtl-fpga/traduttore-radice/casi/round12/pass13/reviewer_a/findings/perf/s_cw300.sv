module s_cw300_u(input clk, rst_n, sft, input [7:0] d, output reg [7:0] q); wire [7:0] w; assign w[3:0] = 0; assign w[7:4] = d[3:0]; always @(posedge clk) q <= w ^ q; endmodule
module s_cw300(input clk, rst_n, sft, input [7:0] d, output [7:0] y); wire [7:0] c [0:300]; assign c[0] = d; assign y = c[300];
  genvar g; generate for (g = 0; g < 300; g = g + 1) begin : l s_cw300_u u(clk, rst_n, sft, c[g], c[g+1]); end endgenerate
endmodule
