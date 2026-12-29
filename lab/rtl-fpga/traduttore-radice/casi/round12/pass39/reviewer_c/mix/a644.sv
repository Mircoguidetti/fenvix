module a644(input clk, input ck2, input rn, input en, input [0:0] a, b, input [3:0] i, output logic [0:0] q1, q2, q3);
 
 logic [0:0] t; assign t = a ^ b;
 logic [5:0] h;
 always_ff @(negedge clk or negedge rn) if (!rn) begin h[1] <= 0; h[3] <= 0; end else begin h[1] <= t; if (en) h[3] <= h[1]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[2] <= 0; h[4] <= 1; h[5] <= 0; end else begin h[2] <= (h[5] + h[5]); if (en) h[4] <= (a | t); if (en) h[5] <= (h[2] ^ a); end
 always_comb begin if (en) h[0] = (h[5] - (a & h[5])); else h[0] = (h[4] | h[1]); end
 assign q1 = h[i];
 always_ff @(posedge clk) q2 <= h[i];
 assign q3 = ^h;
endmodule
