module b267(input clk, input ck2, input rn, input en, input [0:0] a, b, input [3:0] i, output logic [0:0] q1, q2, q3);
 
 logic [0:0] t; always_ff @(posedge clk) t = a + 1'(1);
 logic [3:0] h; logic [3:0] hr;
 always_ff @(posedge clk) begin if (en) hr[1] <= h[2]; hr[3] <= (h[0] - b); end
 assign h[1] = hr[1];
 assign h[3] = hr[3];
 always_comb begin if (en) h[0] = (h[1] & a); else h[0] = t; end
 always_comb begin if (en) h[2] = (h[1] - b); else h[2] = h[3]; end
 assign q1 = h[$signed(i)];
 always_ff @(posedge clk) q2 <= h[$signed(i)];
 assign q3 = ^h;
endmodule
