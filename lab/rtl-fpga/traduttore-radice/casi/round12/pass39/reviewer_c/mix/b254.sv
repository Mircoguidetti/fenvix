module b254(input clk, input ck2, input rn, input en, input [12:0] a, b, input [3:0] i, output logic [12:0] q1, q2, q3);
 
 logic [12:0] t; assign t = a ^ b;
 logic [4:0][12:0] h; logic [4:0][12:0] hr;
 always_ff @(negedge clk or negedge rn) if (!rn) begin hr[0] <= 2; hr[2] <= 3; end else begin hr[0] <= h[0]; if (en) hr[2] <= h[1]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[1] <= 2; hr[3] <= 3; end else begin if (en) hr[1] <= t; hr[3] <= h[4]; end
 assign h[0] = hr[0];
 assign h[1] = hr[1];
 assign h[2] = hr[2];
 assign h[3] = hr[3];
 always_comb begin if (en) h[4] = h[0]; else h[4] = h[1]; end
 assign q1 = h[i[1:0]];
 always_ff @(posedge ck2) q2 <= h[i[1:0]];
 assign q3 = h[0];
endmodule
