module case_11201941(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, output logic [2:0] c0, output logic [2:0] c1, output logic [2:0] c2, output logic [2:0] c3, output [3:0] y);
 logic [1:0] a0 [4]; initial begin a0[2] = 2'd0; a0[3] = 2'd3; end
 always @(posedge clk) if (en[0]) a0[ad[1:0]] <= d;
 logic [1:0] p0; initial p0 = 0;
 always @(posedge clk) p0 <= ad;
 localparam logic [3:0] t1 [4] = '{4'd15, 4'd4, 4'd13, 4'd5}; logic [3:0] a1 [4]; initial for (int i=0; i<4; i++) a1[i] = t1[i] + 1;
 always @(posedge clk) if (en[1]) a1[ad[1:0]] <= d;
 logic [1:0] p1;
 always @(posedge clk) p1 <= ad;
 logic [0:0] a2 [2];
 always @(posedge clk) if (en[2]) a2[ad[0]] <= d;
 logic [1:0] p2 = 1;
 always @(posedge clk) p2 <= p2 + 1;
 wire w0 = !(a1[2] > 2);
 wire w1 = (p1[1] | ~((a2[ad[0]] == 0)));
 logic w2; always_comb w2 = ((a1[2] > 2) & (a2[ad[0]] == 1));
 logic [2:0] k0 = 7; assign c0 = k0;
 always @(posedge p1[1]) k0 <= k0 + 3;
 logic [2:0] k1; assign c1 = k1;
 always @(posedge p0[1]) k1 <= k1 + 1;
 logic [2:0] k2; assign c2 = k2;
 always @(negedge w0) k2 <= k2 + d;
 logic [2:0] k3; assign c3 = k3;
 always @(w0 or negedge w2) k3 <= k3 + 3;
 assign y = {w1, w2, w0, w0};
endmodule
