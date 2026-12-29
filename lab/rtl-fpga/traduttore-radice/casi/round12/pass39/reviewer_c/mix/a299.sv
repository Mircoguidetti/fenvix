module a299(input clk, input ck2, input rn, input en, input [12:0] a, b, input [3:0] i, output logic [12:0] q1, q2, q3);
 
 logic [12:0] t; always_ff @(posedge clk) t = a + 13'(1);
 logic [12:0] h [0:1][0:2];
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0][0] <= 3; end else begin h[0][0] <= t; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0][1] <= 3; end else begin if (en) h[0][1] <= t; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0][2] <= 2; end else begin if (en) h[0][2] <= h[0][1]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[1][0] <= 0; end else begin h[1][0] <= h[1][1]; end
 assign h[1][1] = h[1][0];
 always_comb begin if (en) h[1][2] = (a | (h[0][1] + h[0][0])); else h[1][2] = h[0][1]; end
 assign q1 = h[i[0]][i];
 assign q2 = h[0][0];
 assign q3 = h[1][0];
endmodule
