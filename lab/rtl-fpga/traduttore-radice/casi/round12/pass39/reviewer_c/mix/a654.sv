module a654(input clk, input ck2, input rn, input en, input [0:0] a, b, input [3:0] i, output logic [0:0] q1, q2, q3);
 
 logic [0:0] t; assign t = a ^ b;
 logic [7:0] h;
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0] <= 1; h[3] <= 1; end else begin if (en) h[0] <= t; if (en) h[3] <= h[1]; end
 always_ff @(posedge ck2 or negedge rn) if (!rn) begin h[4] <= 1; end else begin h[4] <= a; end
 always_ff @(posedge ck2 or negedge rn) if (!rn) begin h[6] <= 0; end else begin if (en) h[6] <= (a | a); end
 always_latch if (en) h[1] = b;
 always_comb begin if (en) h[2] = h[4]; else h[2] = h[4]; end
 assign h[5] = h[6];
 always_latch if (en) h[7] = a;
 assign q1 = h[i[1:0]];
 assign q2 = h[5];
 assign q3 = ^h;
endmodule
