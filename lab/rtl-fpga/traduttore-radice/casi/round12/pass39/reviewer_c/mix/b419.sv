module b419(input clk, input ck2, input rn, input en, input [32:0] a, b, input [3:0] i, output logic [32:0] q1, q2, q3);
 
 logic [32:0] t; always_ff @(posedge clk) t = a + 33'(1);
 logic [32:0] h [0:1][0:3]; logic [32:0] hr [0:1][0:3];
 always_ff @(negedge clk) if (!rn) begin hr[0][2] <= 0; end else begin hr[0][2] <= b; end
 always_ff @(posedge clk) if (!rn) begin hr[0][3] <= 2; hr[1][0] <= 2; hr[1][2] <= 0; hr[1][3] <= 1; end else begin hr[0][3] <= h[0][1]; hr[1][0] <= b; if (en) hr[1][2] <= a; if (en) hr[1][3] <= (a | h[1][1]); end
 assign h[0][2] = hr[0][2];
 assign h[0][3] = hr[0][3];
 assign h[1][0] = hr[1][0];
 assign h[1][2] = hr[1][2];
 assign h[1][3] = hr[1][3];
 always_latch if (en) h[0][0] = a;
 always_comb begin if (en) h[0][1] = h[1][2]; else h[0][1] = h[1][2]; end
 assign h[1][1] = t;
 assign q1 = h[i[0]][(i+1)];
 assign q2 = h[0][0];
 assign q3 = h[1][3];
endmodule
