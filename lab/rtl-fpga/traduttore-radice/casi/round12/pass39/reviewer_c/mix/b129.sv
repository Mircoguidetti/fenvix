module b129(input clk, input ck2, input rn, input en, input [69:0] a, b, input [3:0] i, output logic [69:0] q1, q2, q3);
 
 logic [69:0] t; always_ff @(posedge clk) t = a + 70'(1);
 logic signed [69:0] h [-2:4]; logic signed [69:0] hr [-2:4];
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[-2] <= 2; end else begin hr[-2] <= h[4]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[2] <= 1; end else begin hr[2] <= (h[-1] & a); end
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[3] <= 1; end else begin hr[3] <= h[4]; end
 assign h[-2] = hr[-2];
 assign h[2] = hr[2];
 assign h[3] = hr[3];
 always_comb begin if (en) h[-1] = h[3]; else h[-1] = b; end
 assign h[0] = h[3];
 always_comb begin if (en) h[4] = ((h[0] ^ (h[-2] & b)) ^ h[0]); else h[4] = a; end
 assign q1 = h[i];
 always_ff @(posedge ck2) q2 <= h[i];
 always_ff @(posedge clk) q3 <= $past(h[-1]) ^ h[2];
endmodule
