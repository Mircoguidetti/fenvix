module a459(input clk, input ck2, input rn, input en, input [69:0] a, b, input [3:0] i, output logic [69:0] q1, q2, q3);
 
 logic [69:0] t; always_ff @(posedge clk) t = a + 70'(1);
 logic [69:0] h [-2:5];
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[-2] <= 2; end else begin h[-2] <= a; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[-1] <= 2; end else begin if (en) h[-1] <= t; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[2] <= 1; end else begin h[2] <= t; end
 always_ff @(posedge ck2 or negedge rn) if (!rn) begin h[0] <= 0; end else begin h[0] <= h[-2]; end
 always_ff @(posedge ck2 or negedge rn) if (!rn) begin h[3] <= 1; end else begin h[3] <= (h[5] ^ h[-2]); end
 always_ff @(posedge ck2 or negedge rn) if (!rn) begin h[4] <= 1; end else begin h[4] <= a; end
 always_comb begin if (en) h[1] = t; else h[1] = a; end
 assign h[5] = h[4];
 assign q1 = h[i];
 always_ff @(posedge ck2) q2 <= h[i];
 always_ff @(posedge clk) q3 <= $past(h[-2]) ^ h[1];
endmodule
