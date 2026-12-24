module un1(input clk, input [7:0] d, output reg [7:0] q);
  always @(posedge clk) begin /*verilator unroll_disable*/ for (int i = 0; i < 8; i = i + 1) q[i] <= q[(i+7)%8] ^ d[i]; end
endmodule
