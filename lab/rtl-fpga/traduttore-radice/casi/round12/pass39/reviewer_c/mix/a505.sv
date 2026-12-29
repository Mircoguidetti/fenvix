module a505(input clk, input ck2, input rn, input en, input [7:0] a, b, input [3:0] i, output logic [7:0] q1, q2, q3);
 
 logic [7:0] t; assign t = a ^ b;
 logic signed [7:0] h [-2:1];
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[-1] <= 3; h[1] <= 1; end else begin h[-1] <= b; if (en) h[1] <= h[-2]; end
 always_comb begin if (en) h[-2] = h[1]; else h[-2] = ((h[-1] & h[-1]) + t); end
 always_comb begin if (en) h[0] = b; else h[0] = h[1]; end
 assign q1 = h[i];
 assign q2 = h[-2];
 assign q3 = h[0];
endmodule
