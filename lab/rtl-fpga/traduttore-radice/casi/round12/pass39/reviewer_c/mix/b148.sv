module b148(input clk, input ck2, input rn, input en, input [32:0] a, b, input [3:0] i, output logic [32:0] q1, q2, q3);
 
 logic [32:0] t; assign t = a ^ b;
 logic [32:0] h [0:1][0:2]; logic [32:0] hr [0:1][0:2];
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[0][0] <= 2; hr[0][1] <= 1; end else begin hr[0][0] <= (h[0][1] | h[1][0]); hr[0][1] <= h[0][2]; end
 always_ff @(negedge clk or negedge rn) if (!rn) begin hr[1][0] <= 3; end else begin hr[1][0] <= a; end
 assign h[0][0] = hr[0][0];
 assign h[0][1] = hr[0][1];
 assign h[1][0] = hr[1][0];
 always_comb begin if (en) h[0][2] = a; else h[0][2] = h[0][1]; end
 assign h[1][2] = (h[1][0] + (t ^ h[1][0]));
 assign q1 = h[i[0]][$signed(i)];
 assign q2 = a;
 assign q3 = h[0][2];
endmodule
