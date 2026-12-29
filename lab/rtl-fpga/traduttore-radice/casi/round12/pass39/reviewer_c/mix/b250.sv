module b250(input clk, input ck2, input rn, input en, input [7:0] a, b, input [3:0] i, output logic [7:0] q1, q2, q3);
 
 logic [7:0] t; always_ff @(posedge clk) t = a + 8'(1);
 logic [7:0] h [6:1]; logic [7:0] hr [6:1];
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[1] <= 1; end else begin if (en) hr[1] <= h[2]; end
 always_ff @(posedge ck2 or negedge rn) if (!rn) begin hr[4] <= 0; hr[5] <= 0; end else begin hr[4] <= h[4]; if (en) hr[5] <= h[1]; end
 assign h[1] = hr[1];
 assign h[4] = hr[4];
 assign h[5] = hr[5];
 always_comb begin if (en) h[2] = h[5]; else h[2] = (h[1] | b); end
 always_comb begin if (en) h[3] = (b ^ h[2]); else h[3] = h[4]; end
 assign h[6] = (h[5] ^ h[1]);
 assign q1 = h[i];
 assign q2 = h[2];
 assign q3 = h[5];
endmodule
