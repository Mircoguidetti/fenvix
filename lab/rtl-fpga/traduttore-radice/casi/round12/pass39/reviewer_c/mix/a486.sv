module a486(input clk, input ck2, input rn, input en, input [0:0] a, b, input [3:0] i, output logic [0:0] q1, q2, q3);
 
 logic [0:0] t; assign t = a ^ b;
 logic [3:0] h;
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0] <= 1; end else begin if (en) h[0] <= h[3]; end
 always_ff @(negedge clk or negedge rn) if (!rn) begin h[2] <= 1; end else begin if (en) h[2] <= h[2]; end
 always_latch if (en) h[1] = t;
 assign h[3] = h[2];
 assign q1 = h[(i+1)];
 always_ff @(posedge ck2) q2 <= h[(i+1)];
 assign q3 = ^h;
endmodule
