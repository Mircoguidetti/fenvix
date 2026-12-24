module w3(input clk, input rst_n, input sel, input [5:0] d, input [5:0] e, output reg [5:0] q10, output [3:0] p);
  reg a5 = 0; always @(posedge clk) a5 = ~a5;
  wire h8, h9;
  assign h9 = a5 | h8;
  assign h8 = (~sel) & h9;
  always_ff @(posedge a5 iff (h8 & h9)) q10 <= e;
  assign p = {a5,1'b0,h8,h9};
endmodule
