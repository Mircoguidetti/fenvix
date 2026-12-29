module b514(input clk, input ck2, input rn, input en, input [0:0] a, b, input [3:0] i, output logic [0:0] q1, q2, q3);
 
 logic [0:0] t; assign t = a ^ b;
 logic [0:0] h [0:1][0:2]; logic [0:0] hr [0:1][0:2];
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[0][0] <= 1; hr[0][1] <= 0; hr[1][0] <= 0; hr[1][1] <= 0; end else begin hr[0][0] <= ((t - (h[1][0] + h[0][1])) ^ (h[1][1] ^ (t ^ h[1][1]))); hr[0][1] <= h[1][0]; hr[1][0] <= (h[1][1] | a); if (en) hr[1][1] <= h[0][0]; end
 assign h[0][0] = hr[0][0];
 assign h[0][1] = hr[0][1];
 assign h[1][0] = hr[1][0];
 assign h[1][1] = hr[1][1];
 assign h[0][2] = h[0][0];
 assign h[1][2] = h[0][1];
 assign q1 = h[i[0]][i];
 assign q2 = h[0][2];
 assign q3 = h[1][0];
endmodule
