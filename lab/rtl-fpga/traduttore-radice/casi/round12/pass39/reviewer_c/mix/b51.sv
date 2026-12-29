module b51(input clk, input ck2, input rn, input en, input [69:0] a, b, input [3:0] i, output logic [69:0] q1, q2, q3);
 typedef struct packed {logic v; logic [68:0] d;} st_t;
 logic [69:0] t; assign t = a ^ b;
 st_t h [0:3]; st_t hr [0:3];
 always_ff @(posedge clk or negedge rn) if (!rn) begin hr[0] <= 0; hr[1] <= 0; end else begin hr[0] <= h[1]; hr[1] <= h[1]; end
 assign h[0] = hr[0];
 assign h[1] = hr[1];
 assign h[2] = (h[0] + h[1]);
 always_latch if (en) h[3] = a;
 assign q1 = h[i];
 assign q2 = ((a - (h[0] | a)) ^ (h[3] - t));
 assign q3 = h[3];
endmodule
