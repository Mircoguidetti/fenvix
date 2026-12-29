module a594(input clk, input ck2, input rn, input en, input [7:0] a, b, input [3:0] i, output logic [7:0] q1, q2, q3);
 
 logic [7:0] t; assign t = a ^ b;
 logic [7:0] h [0:1][0:1];
 always_ff @(negedge clk) begin h[0][0] <= h[1][1]; end
 always_ff @(posedge clk) begin if (en) h[0][1] <= h[1][0]; end
 always_ff @(posedge ck2) begin if (en) h[1][0] <= (h[1][1] ^ h[1][0]); end
 assign h[1][1] = h[1][0];
 assign q1 = h[i[0]][(i+1)];
 assign q2 = ((h[0][1] + a) ^ (h[1][1] | (b ^ h[1][0])));
 assign q3 = h[1][0];
endmodule
