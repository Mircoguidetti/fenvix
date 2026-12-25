// 1000 units with a calculation that the C++ of Verilator gets wrong
module sg1000_u(input clk, input [7:0] d, input [2:0] s, output reg [31:0] q); always @(posedge clk) q <= (~{31'd0, d != q[7:0]}) >> s; endmodule
module sg1000(input clk, input [7:0] d, input [2:0] s, output [31:0] y); wire [31:0] c [0:1000]; assign c[0] = d; assign y = c[1000];
  genvar g; generate for (g = 0; g < 1000; g = g + 1) begin : l sg1000_u u(clk, c[g][7:0], s, c[g+1]); end endgenerate
endmodule
