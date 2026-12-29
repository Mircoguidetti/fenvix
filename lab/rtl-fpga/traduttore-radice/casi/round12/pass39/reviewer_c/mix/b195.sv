module b195(input clk, input ck2, input rn, input en, input [7:0] a, b, input [3:0] i, output logic [7:0] q1, q2, q3);
 
 logic [7:0] t; always_ff @(posedge clk) t = a + 8'(1);
 logic [7:0] h [1:7]; logic [7:0] hr [1:7];
 always_ff @(negedge clk) if (!rn) begin hr[2] <= 0; end else begin if (en) hr[2] <= h[1]; end
 always_ff @(negedge clk) if (!rn) begin hr[3] <= 3; end else begin hr[3] <= h[6]; end
 always_ff @(posedge clk) if (!rn) begin hr[4] <= 1; hr[5] <= 0; hr[7] <= 3; end else begin hr[4] <= t; hr[5] <= h[6]; if (en) hr[7] <= h[1]; end
 assign h[2] = hr[2];
 assign h[3] = hr[3];
 assign h[4] = hr[4];
 assign h[5] = hr[5];
 assign h[7] = hr[7];
 always_comb begin if (en) h[1] = h[7]; else h[1] = h[5]; end
 assign h[6] = (h[2] + (h[2] + h[7]));
 assign q1 = h[i];
 always_ff @(posedge clk) q2 <= h[i];
 assign q3 = h[5];
endmodule
