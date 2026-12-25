module z07(input clk, input [4:0] a, input [31:0] i0, input signed [3:0] i3, input [1:0] i, output [95:0] o, output reg [31:0] r);
  logic [95:0] c;
  always_comb begin c = {2{i0}}; if (i3[0]) c[((2 - i) * 1 + 4) -: 8] = a; end
  always_ff @(posedge clk) r <= 8'(i0 | c[((1 - i) * 1 + 0) +: 39]);
  assign o = c;
endmodule
