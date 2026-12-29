module b90(input clk, input ck2, input rn, input en, input [32:0] a, b, input [3:0] i, output logic [32:0] q1, q2, q3);
 
 logic [32:0] t; always_ff @(posedge clk) t = a + 33'(1);
 logic signed [32:0] h [3:0]; logic signed [32:0] hr [3:0];
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[0] <= 0; end else begin if (en) hr[0] <= h[1]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[1] <= 1; end else begin hr[1] <= h[2]; end
 assign h[0] = hr[0];
 assign h[1] = hr[1];
 assign h[2] = h[0];
 always_latch if (en) h[3] = b;
 assign q1 = h[i];
 always_ff @(posedge clk) q2 <= h[i];
 assign q3 = h[0];
endmodule
