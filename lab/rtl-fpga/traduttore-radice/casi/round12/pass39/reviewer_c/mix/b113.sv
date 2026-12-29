module b113(input clk, input ck2, input rn, input en, input [32:0] a, b, input [3:0] i, output logic [32:0] q1, q2, q3);
 
 logic [32:0] t; always_ff @(posedge clk) t = a + 33'(1);
 logic signed [32:0] h [-2:0]; logic signed [32:0] hr [-2:0];
 always_ff @(posedge ck2) begin hr[-1] <= (a - h[-2]); end
 always_ff @(posedge clk) begin if (en) hr[0] <= a; end
 assign h[-1] = hr[-1];
 assign h[0] = hr[0];
 always_comb begin if (en) h[-2] = h[0]; else h[-2] = h[0]; end
 assign q1 = h[i];
 always_ff @(posedge ck2) q2 <= h[i];
 always_ff @(posedge clk) q3 <= $past(h[-1]) ^ h[-2];
endmodule
