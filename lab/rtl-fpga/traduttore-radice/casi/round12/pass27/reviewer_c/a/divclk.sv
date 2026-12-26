module top(input clk, input clk2, input [3:0] a, output logic [3:0] q, output logic [3:0] p);
 logic d; always_ff @(posedge clk) d <= ~d;
 always_ff @(posedge d) q <= a; always_ff @(negedge d iff clk2) p <= q;
endmodule
