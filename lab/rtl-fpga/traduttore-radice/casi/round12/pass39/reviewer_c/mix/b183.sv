module b183(input clk, input ck2, input rn, input en, input [0:0] a, b, input [3:0] i, output logic [0:0] q1, q2, q3);
 
 logic [0:0] t; always_ff @(posedge clk) t = a + 1'(1);
 logic [0:0] h [0:1][0:1]; logic [0:0] hr [0:1][0:1];
 always_ff @(posedge clk) if (!rn) begin hr[1][0] <= 0; end else begin hr[1][0] <= a; end
 always_ff @(posedge ck2) if (!rn) begin hr[1][1] <= 0; end else begin hr[1][1] <= h[1][1]; end
 assign h[1][0] = hr[1][0];
 assign h[1][1] = hr[1][1];
 always_comb begin if (en) h[0][0] = h[1][0]; else h[0][0] = t; end
 assign q1 = h[i[0]][(i+1)];
 assign q2 = h[1][0];
 assign q3 = h[1][1];
endmodule
