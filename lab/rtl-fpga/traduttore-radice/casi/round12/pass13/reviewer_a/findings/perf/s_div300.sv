module s_div300_u(input clk, rst_n, sft, input [7:0] d, output reg [7:0] q); reg [7:0] a, b; always @(posedge clk) begin a <= d; b <= d ^ q; q <= a / b; end endmodule
module s_div300(input clk, rst_n, sft, input [7:0] d, output [7:0] y); wire [7:0] c [0:300]; assign c[0] = d; assign y = c[300];
  genvar g; generate for (g = 0; g < 300; g = g + 1) begin : l s_div300_u u(clk, rst_n, sft, c[g], c[g+1]); end endgenerate
endmodule
