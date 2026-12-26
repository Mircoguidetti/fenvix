module top(input clk, input [3:0] a, output logic [3:0] q, output logic [3:0] p);
 logic d = 1; always_ff @(posedge clk) d <= ~d;
 always_ff @(posedge d) q <= q + 1; always_ff @(negedge d) p <= p + a;
endmodule
