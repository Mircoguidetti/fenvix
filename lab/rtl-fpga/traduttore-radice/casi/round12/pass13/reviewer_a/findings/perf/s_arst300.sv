module s_arst300_u(input clk, rst_n, sft, input [7:0] d, output reg [7:0] q); wire r = ~rst_n; wire r2 = r | sft; always @(posedge clk or posedge r2) if (r2) q <= 0; else q <= d + 1; endmodule
module s_arst300(input clk, rst_n, sft, input [7:0] d, output [7:0] y); wire [7:0] c [0:300]; assign c[0] = d; assign y = c[300];
  genvar g; generate for (g = 0; g < 300; g = g + 1) begin : l s_arst300_u u(clk, rst_n, sft, c[g], c[g+1]); end endgenerate
endmodule
