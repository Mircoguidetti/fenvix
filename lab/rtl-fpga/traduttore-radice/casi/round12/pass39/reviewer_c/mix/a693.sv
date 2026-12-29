module a693(input clk, input ck2, input rn, input en, input [3:0] a, b, input [3:0] i, output logic [3:0] q1, q2, q3);
 typedef struct packed {logic v; logic [2:0] d;} st_t;
 logic [3:0] t; assign t = a ^ b;
 st_t h [0:5];
 always_ff @(posedge ck2 or negedge rn) if (!rn) begin h[2] <= 0; h[5] <= 1; end else begin h[2] <= a; if (en) h[5] <= b; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[3] <= 0; end else begin if (en) h[3] <= t; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[4] <= 1; end else begin h[4] <= b; end
 always_comb begin if (en) h[0] = h[5]; else h[0] = h[5]; end
 always_latch if (en) h[1] = b;
 assign q1 = h[(i+1)];
 assign q2 = h[2];
 assign q3 = h[2];
endmodule
