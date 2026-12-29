module a575(input clk, input ck2, input rn, input en, input [32:0] a, b, input [3:0] i, output logic [32:0] q1, q2, q3);
 
 logic [32:0] t; always_ff @(posedge clk) t = a + 33'(1);
 logic [32:0] h [0:1][0:2];
 always_ff @(negedge clk or negedge rn) if (!rn) begin h[0][0] <= 0; end else begin if (en) h[0][0] <= h[0][0]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0][1] <= 1; end else begin if (en) h[0][1] <= h[1][1]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0][2] <= 3; end else begin h[0][2] <= h[0][1]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[1][1] <= 1; end else begin h[1][1] <= b; end
 always_latch if (en) h[1][0] = b;
 always_comb begin if (en) h[1][2] = h[0][1]; else h[1][2] = (h[0][2] | h[1][1]); end
 assign q1 = h[i[0]][$signed(i)];
 assign q2 = h[0][2];
 assign q3 = h[0][0];
endmodule
