module b201(input clk, input ck2, input rn, input en, input [32:0] a, b, input [3:0] i, output logic [32:0] q1, q2, q3);
 
 logic [32:0] t; always_ff @(posedge clk) t = a + 33'(1);
 logic [2:0][32:0] h; logic [2:0][32:0] hr;
 always_ff @(negedge clk or negedge rn) if (!rn) begin hr[0] <= 3; end else begin hr[0] <= h[2]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[1] <= 1; end else begin hr[1] <= ((t & h[2]) & h[2]); end
 assign h[0] = hr[0];
 assign h[1] = hr[1];
 always_comb begin if (en) h[2] = a; else h[2] = ((h[0] ^ (a + h[0])) - h[0]); end
 assign q1 = h[i];
 assign q2 = b;
 assign q3 = h[1];
endmodule
