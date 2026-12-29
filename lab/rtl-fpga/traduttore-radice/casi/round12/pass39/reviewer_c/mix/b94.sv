module b94(input clk, input ck2, input rn, input en, input [3:0] a, b, input [3:0] i, output logic [3:0] q1, q2, q3);
 
 logic [3:0] t; always_ff @(posedge clk) t = a + 4'(1);
 logic [3:0] h [0:6]; logic [3:0] hr [0:6];
 always_ff @(posedge clk) begin if (en) hr[0] <= h[4]; end
 always_ff @(posedge clk) begin hr[4] <= t; end
 always_ff @(posedge clk) begin hr[6] <= (h[1] - (h[3] - (a ^ t))); end
 always_ff @(negedge clk) begin hr[1] <= h[2]; end
 assign h[0] = hr[0];
 assign h[1] = hr[1];
 assign h[4] = hr[4];
 assign h[6] = hr[6];
 always_comb begin if (en) h[2] = h[6]; else h[2] = h[1]; end
 assign h[3] = h[1];
 assign h[5] = (h[4] + (h[3] & h[0]));
 assign q1 = h[i];
 always_ff @(posedge clk) q2 <= h[i];
 always_ff @(posedge clk) q3 <= $past(h[6]) ^ h[5];
endmodule
