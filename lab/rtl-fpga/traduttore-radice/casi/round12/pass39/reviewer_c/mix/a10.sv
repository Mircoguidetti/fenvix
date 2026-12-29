module a10(input clk, input ck2, input rn, input en, input [0:0] a, b, input [3:0] i, output logic [0:0] q1, q2, q3);
 
 logic [0:0] t; assign t = a ^ b;
 logic [6:0] h;
 always_ff @(posedge clk) if (!rn) begin h[0] <= 1; h[1] <= 1; h[4] <= 1; end else begin h[0] <= h[6]; h[1] <= a; h[4] <= h[2]; end
 always_ff @(negedge clk) if (!rn) begin h[2] <= 0; h[5] <= 0; end else begin h[2] <= h[4]; h[5] <= (h[1] | h[0]); end
 always_latch if (en) h[3] = a;
 always_comb begin if (en) h[6] = (h[1] - h[4]); else h[6] = h[2]; end
 assign q1 = h[(i+1)];
 assign q2 = h[3];
 assign q3 = ^h;
endmodule
