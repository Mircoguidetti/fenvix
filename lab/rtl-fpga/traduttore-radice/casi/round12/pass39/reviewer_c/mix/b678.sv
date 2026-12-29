module b678(input clk, input ck2, input rn, input en, input [7:0] a, b, input [3:0] i, output logic [7:0] q1, q2, q3);
 
 logic [7:0] t; assign t = a ^ b;
 logic [7:0] h [2:0]; logic [7:0] hr [2:0];
 always_ff @(negedge clk) begin hr[0] <= b; end
 always_ff @(posedge clk) begin if (en) hr[1] <= h[2]; end
 assign h[0] = hr[0];
 assign h[1] = hr[1];
 assign h[2] = h[1];
 assign q1 = h[$signed(i)];
 always_ff @(posedge clk) q2 <= h[$signed(i)];
 assign q3 = h[0];
endmodule
