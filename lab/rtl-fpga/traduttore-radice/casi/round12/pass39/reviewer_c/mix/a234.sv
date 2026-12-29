module a234(input clk, input ck2, input rn, input en, input [7:0] a, b, input [3:0] i, output logic [7:0] q1, q2, q3);
 
 logic [7:0] t; always_ff @(posedge clk) t = a + 8'(1);
 logic signed [7:0] h [-2:2];
 always_ff @(posedge clk) begin if (en) h[-2] <= t; end
 always_ff @(posedge clk) begin h[1] <= h[1]; end
 always_ff @(posedge clk) begin h[2] <= (h[1] - h[-2]); end
 assign h[-1] = b;
 always_comb begin if (en) h[0] = t; else h[0] = h[-1]; end
 assign q1 = h[(i+1)];
 assign q2 = a;
 always_ff @(posedge clk) q3 <= $past(h[2]) ^ h[-1];
endmodule
