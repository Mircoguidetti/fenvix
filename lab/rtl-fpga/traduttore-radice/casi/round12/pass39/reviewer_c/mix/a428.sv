module a428(input clk, input ck2, input rn, input en, input [69:0] a, b, input [3:0] i, output logic [69:0] q1, q2, q3);
 
 logic [69:0] t; assign t = a ^ b;
 logic signed [69:0] h [1:5];
 always_ff @(negedge clk or negedge rn) if (!rn) begin h[2] <= 1; end else begin if (en) h[2] <= h[2]; end
 always_ff @(negedge clk or negedge rn) if (!rn) begin h[4] <= 0; end else begin if (en) h[4] <= h[1]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[3] <= 1; end else begin if (en) h[3] <= (a ^ h[5]); end
 always_comb begin if (en) h[1] = h[4]; else h[1] = b; end
 always_comb begin if (en) h[5] = ((h[3] + t) | t); else h[5] = h[2]; end
 assign q1 = h[i];
 assign q2 = ((h[3] ^ a) & (h[4] | a));
 assign q3 = h[5];
endmodule
