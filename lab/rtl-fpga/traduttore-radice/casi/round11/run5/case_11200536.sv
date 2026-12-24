module case_11200536(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, output logic [2:0] c0, output logic [2:0] c1, output logic [2:0] c2, output logic [2:0] c3, output [3:0] y);
 logic [0:0] a0 [4]; initial begin a0[1] = 1'd1; a0[2] = 1'd1; a0[3] = 1'd1; end
 always @(posedge clk) if (en[0]) a0[ad[1:0]] <= d;
 logic [1:0] p0;
 always @(posedge clk) p0 <= p0 + 1;
 logic [2:0] a1 [2]; initial begin a1[0] = 3'd0; a1[1] = 3'd6; end
 always @(posedge clk) if (en[1]) a1[ad[0]] <= d;
 logic [1:0] p1 = 3; initial p1 = 0;
 always @(posedge clk) p1 <= p1 + 1;
 wire w0 = p1[0];
 wire w1 = (a1[0] > 5);
 wire w2 = ((a0[0] == 1) ^ p1[0]);
 logic [2:0] k0; assign c0 = k0;
 always @(w1 or posedge w2) k0 <= k0 + 1;
 logic [2:0] k1 = 2; assign c1 = k1;
 always @(negedge w0) k1 <= k1 + 1;
 logic [2:0] k2 = 7; assign c2 = k2;
 always @(w1) k2 <= k2 + d;
 logic [2:0] k3 = 3; assign c3 = k3;
 always @(p0[0]) k3 <= k3 + d;
 assign y = {w1, w1, w0, w2};
endmodule
