module a569(input clk, input ck2, input rn, input en, input [69:0] a, b, input [3:0] i, output logic [69:0] q1, q2, q3);
 typedef struct packed {logic v; logic [68:0] d;} st_t;
 logic [69:0] t; assign t = a ^ b;
 st_t h [0:6];
 always_ff @(posedge clk) begin if (en) h[0] <= h[3]; end
 always_ff @(posedge clk) begin h[1] <= h[4]; end
 always_ff @(posedge clk) begin h[3] <= (h[6] + h[1]); end
 always_ff @(posedge clk) begin h[4] <= h[5]; end
 always_ff @(posedge clk) begin h[6] <= h[3]; end
 assign h[2] = b;
 always_latch if (en) h[5] = t;
 assign q1 = h[$signed(i)];
 assign q2 = a;
 always_ff @(posedge clk) q3 <= $past(h[3]) ^ h[4];
endmodule
