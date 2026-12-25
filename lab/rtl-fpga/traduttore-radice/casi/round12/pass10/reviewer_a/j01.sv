// q: Verilator writes the shift on a negative `int` (known, with a NOTE). y has nothing to do with it
module j01(input clk, input [15:0] a, input [15:0] b, input [4:0] i, input [7:0] d, input [7:0] e, output reg [31:0] q, output [7:0] y);
  reg [7:0] r; reg [15:0] m [0:3];
  always @(posedge clk) begin m[a[1:0]] <= b; q <= (~32'(m[b[1:0]] < m[a[3:2]])) >> i; r <= d + e; end
  assign y = r ^ e;
endmodule
