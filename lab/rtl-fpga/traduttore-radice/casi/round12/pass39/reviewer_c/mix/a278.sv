module a278(input clk, input ck2, input rn, input en, input [7:0] a, b, input [3:0] i, output logic [7:0] q1, q2, q3);
 
 logic [7:0] t; always_ff @(posedge clk) t = a + 8'(1);
 logic [4:0][7:0] h;
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0] <= 3; end else begin if (en) h[0] <= h[2]; end
 always_ff @(posedge ck2 or negedge rn) if (!rn) begin h[2] <= 0; end else begin h[2] <= t; end
 always_ff @(negedge clk or negedge rn) if (!rn) begin h[4] <= 3; end else begin if (en) h[4] <= h[3]; end
 always_latch if (en) h[1] = ((t + b) - t);
 always_comb begin if (en) h[3] = (h[2] - h[2]); else h[3] = h[4]; end
 assign q1 = h[i[1:0]];
 assign q2 = h[2];
 always_ff @(posedge clk) q3 <= $past(h[2]) ^ h[2];
endmodule
