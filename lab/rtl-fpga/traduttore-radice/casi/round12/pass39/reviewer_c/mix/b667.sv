module b667(input clk, input ck2, input rn, input en, input [0:0] a, b, input [3:0] i, output logic [0:0] q1, q2, q3);
 
 logic [0:0] t; assign t = a ^ b;
 logic [2:0] h; logic [2:0] hr;
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[1] <= 1; end else begin hr[1] <= h[1]; end
 always_ff @(negedge clk or negedge rn) if (!rn) begin hr[2] <= 0; end else begin hr[2] <= h[0]; end
 assign h[1] = hr[1];
 assign h[2] = hr[2];
 always_comb begin if (en) h[0] = h[2]; else h[0] = h[1]; end
 assign q1 = h[i[1:0]];
 assign q2 = h[2];
 assign q3 = ^h;
endmodule
