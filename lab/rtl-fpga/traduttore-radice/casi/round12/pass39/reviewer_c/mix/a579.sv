module a579(input clk, input ck2, input rn, input en, input [7:0] a, b, input [3:0] i, output logic [7:0] q1, q2, q3);
 
 logic [7:0] t; assign t = a ^ b;
 logic signed [7:0] h [-2:2];
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[-2] <= 2; h[-1] <= 1; h[1] <= 2; end else begin if (en) h[-2] <= h[1]; h[-1] <= h[0]; h[1] <= a; end
 assign h[0] = (t ^ h[-1]);
 assign q1 = h[$signed(i)];
 assign q2 = (((b | h[-1]) + (a + h[0])) ^ h[-2]);
 assign q3 = h[0];
endmodule
