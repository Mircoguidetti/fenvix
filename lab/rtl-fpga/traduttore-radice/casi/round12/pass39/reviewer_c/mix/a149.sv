module a149(input clk, input ck2, input rn, input en, input [0:0] a, b, input [3:0] i, output logic [0:0] q1, q2, q3);
 
 logic [0:0] t; assign t = a ^ b;
 logic [2:0][0:0] h;
 always_ff @(posedge clk) begin h[1] <= h[2]; h[2] <= h[0]; end
 assign h[0] = h[1];
 assign q1 = h[i];
 always_ff @(posedge clk) q2 <= h[i];
 assign q3 = h[0];
endmodule
