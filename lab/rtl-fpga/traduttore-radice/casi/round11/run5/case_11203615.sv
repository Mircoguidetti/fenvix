module case_11203615(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, output logic [2:0] c0, output logic [2:0] c1, output logic [2:0] c2, output logic [2:0] c3, output [3:0] y);
 localparam logic [0:0] t0 [4] = '{1'd1, 1'd0, 1'd0, 1'd1}; logic [0:0] a0 [4] = t0;
 logic [1:0] p0; initial p0 = 0;
 always @(posedge clk) p0 <= ad;
 logic [3:0] a1 [2]; initial begin a1[0] = 4'd7; end
 always @(posedge clk) if (en[1]) a1[ad[0]] <= d;
 logic [1:0] p1 = 2;
 always @(posedge clk) p1 <= p1 + 1;
 localparam logic [2:0] t2 [2] = '{3'd2, 3'd3}; logic [2:0] a2 [2] = t2;
 always @(posedge clk) if (en[2]) a2[ad[0]] <= d;
 logic [1:0] p2; initial p2 = 3;
 always @(posedge clk) p2 <= ad;
 wire w0 = (a0[p0][0] ^ p2[1]);
 wire w1 = ((a1[p1[0]] > 3) & p1[0]);
 logic w2; always_comb w2 = a2[p2[0]][2];
 logic [2:0] k0 = 1; assign c0 = k0;
 always @(p1[0]) k0 <= k0 + 3;
 logic [2:0] k1 = 6; assign c1 = k1;
 always @(w0) k1 <= k1 + 3;
 logic [2:0] k2; assign c2 = k2;
 always @(negedge p0[0]) k2 <= k2 + 3;
 logic [2:0] k3; assign c3 = k3;
 always @(p1[0] or posedge w2) k3 <= k3 + 3;
 assign y = {w2, w1, w2, w1};
endmodule
