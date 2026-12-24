module case_11203578(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, output logic [2:0] c0, output logic [2:0] c1, output logic [2:0] c2, output logic [2:0] c3, output [3:0] y);
 logic [2:0] a0 [4]; initial begin a0[0] = 3'd6; a0[1] = 3'd3; a0[2] = 3'd7; end
 logic [1:0] p0 = 0;
 always @(posedge clk) p0 <= d[1:0];
 logic [2:0] a1 [2] = '{3'd5, 3'd2};
 always @(posedge clk) if (en[1]) a1[ad[0]] <= d;
 logic [1:0] p1;
 always @(posedge clk) p1 <= p1 + 1;
 wire w0 = !(a0[1] > 0);
 wire w1 = ^a1[1];
 wire w2 = !(a0[1] > 0);
 logic l0 = 1; always_latch if (w0) l0 = ^a0[ad];
 logic [2:0] k0 = 2; assign c0 = k0;
 always @(posedge p0[1]) k0 <= k0 + 1;
 logic [2:0] k1 = 0; assign c1 = k1;
 always @(negedge w2) k1 <= k1 + 3;
 logic [2:0] k2 = 2; assign c2 = k2;
 always @(posedge w2) k2 <= k2 + 3;
 logic [2:0] k3 = 6; assign c3 = k3;
 always @(l0) k3 <= k3 + d;
 assign y = {w0, w0, l0, w1};
endmodule
