module s_gate300_u(input clk, rst_n, sft, input [7:0] d, output reg [7:0] q); wire en2 = d[0] & q[1]; reg l; always_latch if (!clk) l = en2; wire g = clk & l; always @(posedge g) q <= d + 1; endmodule
module s_gate300(input clk, rst_n, sft, input [7:0] d, output [7:0] y); wire [7:0] c [0:300]; assign c[0] = d; assign y = c[300];
  genvar g; generate for (g = 0; g < 300; g = g + 1) begin : l s_gate300_u u(clk, rst_n, sft, c[g], c[g+1]); end endgenerate
endmodule
