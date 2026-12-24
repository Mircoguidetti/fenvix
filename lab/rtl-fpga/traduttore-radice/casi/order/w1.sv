module w1(input clk, input rst_n, input sel, input [5:0] d, output [5:0] o);
  reg a1 = 0; always @(posedge clk) a1 = ~a1;
  wire h3, h2;
  assign h3 = a1 | h2;
  assign h2 = sel & h3;
  reg [5:0] q; always @(posedge clk) if (h3) q <= d; else q <= ~d;
  assign o = q;
endmodule
