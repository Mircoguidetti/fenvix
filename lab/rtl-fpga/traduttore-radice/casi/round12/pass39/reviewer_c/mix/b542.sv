module b542(input clk, input ck2, input rn, input en, input [0:0] a, b, input [3:0] i, output logic [0:0] q1, q2, q3);
 
 logic [0:0] t; assign t = a ^ b;
 logic signed [0:0] h [0:5]; logic signed [0:0] hr [0:5];
 always_ff @(posedge ck2) if (!rn) begin hr[0] <= 1; end else begin if (en) hr[0] <= h[4]; end
 always_ff @(posedge clk) if (!rn) begin hr[3] <= 1; end else begin if (en) hr[3] <= h[3]; end
 always_ff @(posedge clk) if (!rn) begin hr[4] <= 0; end else begin if (en) hr[4] <= h[3]; end
 assign h[0] = hr[0];
 assign h[3] = hr[3];
 assign h[4] = hr[4];
 always_latch if (en) h[1] = t;
 always_latch if (en) h[2] = b;
 assign h[5] = h[4];
 assign q1 = h[$signed(i)];
 assign q2 = a;
 always_ff @(posedge clk) q3 <= $past(h[1]) ^ h[4];
endmodule
