module w5(input clk, input sel, input x, input [5:0] e, output reg [5:0] q10);
  reg a5 = 0; always @(posedge clk) a5 <= ~a5;
  reg b; always @(posedge clk) b <= x;
  wire h8, h9;
  assign h9 = b | h8;
  assign h8 = (~sel) & h9;
  always_ff @(posedge a5 iff (h8 & h9)) q10 <= e;
endmodule
