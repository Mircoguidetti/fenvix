module top(input clk, input clk2, input s, input [3:0] a, output logic [3:0] q);
 logic ss; always_ff @(negedge clk) ss <= s;
 wire c = ss ? clk : clk2;
 always_ff @(posedge c) q <= q + a;
endmodule
