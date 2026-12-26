module c15(input clk, c2, input rst, input [3:0] a, output logic [3:0] q, r);
  parameter EN = 0; wire g = EN ? c2 : clk; wire h = EN ? 0 : c2 & rst;
  always_ff @(posedge g or posedge rst) if (rst) q <= 0; else q <= q + a; always_ff @(posedge h) r <= r + a;
endmodule
