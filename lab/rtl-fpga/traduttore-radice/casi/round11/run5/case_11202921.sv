module case_11202921(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, output logic [2:0] c0, output logic [2:0] c1, output logic [2:0] c2, output [3:0] y);
 logic [3:0] a0 [2]; initial begin a0[0] = 4'd11; a0[1] = 4'd9; end
 always @(posedge clk) if (en[0]) a0[ad[0]] <= d;
 logic [1:0] p0 = 1;
 always @(posedge clk) p0 <= d[1:0];
 localparam logic [1:0] a1 [2] = '{2'd1, 2'd3};
 logic [1:0] p1 = 3;
 always @(posedge clk) p1 <= p1 + 1;
 localparam logic [2:0] t2 [2] = '{3'd5, 3'd5}; logic [2:0] a2 [2] = t2;
 always @(posedge clk) if (en[2]) a2[ad[0]] <= d;
 logic [1:0] p2; initial p2 = 0;
 always @(posedge clk) p2 <= p2 + 1;
 logic w0; always_comb w0 = !(a0[ad[0]] > 2);
 wire w1 = (a2[0][2] | ~((a1[p1[0]] == 2)));
 wire w2 = ((a0[ad[0]] > 2) ^ p2[0]);
 logic l0; always_latch if (w0) l0 = a2[0][2];
 logic [2:0] k0; assign c0 = k0;
 always @(negedge w0) k0 <= k0 + 3;
 logic [2:0] k1 = 2; assign c1 = k1;
 always @(a2[0][2]) k1 <= k1 + 1;
 logic [2:0] k2 = 4; assign c2 = k2;
 always @(negedge p1[0]) k2 <= k2 + 1;
 assign y = {w2, w0, l0, w1};
endmodule
