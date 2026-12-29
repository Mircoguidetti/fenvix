module a108(input clk, input ck2, input rn, input en, input [32:0] a, b, input [3:0] i, output logic [32:0] q1, q2, q3);
 
 logic [32:0] t; always_ff @(posedge clk) t = a + 33'(1);
 logic signed [32:0] h [-2:1];
 always_ff @(posedge clk) if (!rn) begin h[-1] <= 2; end else begin if (en) h[-1] <= b; end
 always_ff @(posedge clk) if (!rn) begin h[0] <= 2; end else begin if (en) h[0] <= ((h[1] ^ (a | a)) - h[1]); end
 always_comb begin if (en) h[-2] = h[-1]; else h[-2] = h[0]; end
 always_latch if (en) h[1] = b;
 assign q1 = h[i];
 assign q2 = a;
 assign q3 = h[-1];
endmodule
