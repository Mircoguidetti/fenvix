module a114(input clk, input ck2, input rn, input en, input [12:0] a, b, input [3:0] i, output logic [12:0] q1, q2, q3);
 
 logic [12:0] t; always_ff @(posedge clk) t = a + 13'(1);
 logic [12:0] h [3:0];
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0] <= 2; h[2] <= 1; h[3] <= 2; end else begin if (en) h[0] <= t; h[2] <= h[1]; h[3] <= h[2]; end
 always_comb begin if (en) h[1] = b; else h[1] = h[0]; end
 assign q1 = h[(i+1)];
 always_ff @(posedge clk) q2 <= h[(i+1)];
 assign q3 = h[0];
endmodule
