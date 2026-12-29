module b538(input clk, input ck2, input rn, input en, input [7:0] a, b, input [3:0] i, output logic [7:0] q1, q2, q3);
 
 logic [7:0] t; always_ff @(posedge clk) t = a + 8'(1);
 logic signed [7:0] h [0:4]; logic signed [7:0] hr [0:4];
 always_ff @(posedge clk) if (!rn) begin hr[1] <= 3; hr[3] <= 3; end else begin if (en) hr[1] <= b; if (en) hr[3] <= h[1]; end
 always_ff @(negedge clk) if (!rn) begin hr[2] <= 1; end else begin hr[2] <= h[1]; end
 assign h[1] = hr[1];
 assign h[2] = hr[2];
 assign h[3] = hr[3];
 assign h[0] = h[2];
 always_comb begin if (en) h[4] = (h[0] | b); else h[4] = h[2]; end
 assign q1 = h[$signed(i)];
 always_ff @(posedge clk) q2 <= h[$signed(i)];
 assign q3 = h[1];
endmodule
