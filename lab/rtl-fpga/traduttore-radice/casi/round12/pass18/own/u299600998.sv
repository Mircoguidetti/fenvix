module case_299600998(input clk, input [7:0] a, output logic [7:0] o, output [15:0] p);
 logic [3:0] q = 4'hf; always_ff @(posedge clk) q <= a[3:0];
 wire w0 = ^(q + a[3:0]) | (q[1] & q[0]);
 wire w1 = |(q & ~a[3:0]) ^ (~a[7] & ~a[2]);
 wire w2 = ^(q + a[3:0]) | (a[4] & q[1]);
 wire w3 = q[1];
 wire w4 = |(q & ~a[3:0]) ^ (w0 & w3);
 wire w5 = |(q & ~a[3:0]) ^ (w4 & a[7]);
 wire w6 = ^(q + a[3:0]) | (w3 & w3);
 wire w7 = |(q & ~a[3:0]) ^ (q[1] & q[0]);
 wire g = ~w0 & ~w1 & ~w2 & w3 & ~w4 & ~w5 & w6 & ~w7;
 always_ff @(negedge g) o <= o + 1;
 assign p = {w2 ^ a[2], w2 & w7, w7 ^ a[7], w7 & w7, w1 ^ a[0], w1 & w1};
endmodule
