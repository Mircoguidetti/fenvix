// 2000 copies of a register with an enable, one after the other
module reg2000_u(input clk, en, input [7:0] d, output reg [7:0] q); always @(posedge clk) if (en) q <= d; endmodule
module reg2000(input clk, en, input [7:0] d, output [7:0] y); wire [7:0] c [0:2000]; assign c[0] = d; assign y = c[2000];
  genvar g; generate for (g = 0; g < 2000; g = g + 1) begin : l reg2000_u u(clk, en, c[g], c[g+1]); end endgenerate
endmodule
