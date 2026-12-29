module b320(input clk, input ck2, input rn, input en, input [12:0] a, b, input [3:0] i, output logic [12:0] q1, q2, q3);
 
 logic [12:0] t; always_ff @(posedge clk) t = a + 13'(1);
 logic [12:0] h [0:1][0:2]; logic [12:0] hr [0:1][0:2];
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[0][0] <= 2; hr[0][1] <= 3; hr[0][2] <= 3; hr[1][1] <= 3; hr[1][2] <= 0; end else begin hr[0][0] <= (t ^ h[1][0]); if (en) hr[0][1] <= h[0][0]; if (en) hr[0][2] <= ((h[1][0] | (h[1][0] ^ a)) - h[0][1]); hr[1][1] <= (h[1][2] + h[0][1]); hr[1][2] <= h[1][0]; end
 assign h[0][0] = hr[0][0];
 assign h[0][1] = hr[0][1];
 assign h[0][2] = hr[0][2];
 assign h[1][1] = hr[1][1];
 assign h[1][2] = hr[1][2];
 assign h[1][0] = a;
 assign q1 = h[i[0]][i];
 assign q2 = (h[1][0] & b);
 assign q3 = h[0][1];
endmodule
