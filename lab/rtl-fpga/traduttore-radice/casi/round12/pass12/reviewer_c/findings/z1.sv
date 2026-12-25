// two clocks; the ratio of two registers, one per domain
module z1(input clk, input ck2, input [5:0] a, output logic [5:0] y, output logic [5:0] z);
  logic [5:0] p, q, r; 
  always_ff @(posedge clk) p <= a; always_ff @(posedge ck2) q <= a; always_ff @(posedge clk) r <= a;
  always_ff @(posedge clk) y <= p / q; always_ff @(posedge ck2) z <= p / r;
endmodule
