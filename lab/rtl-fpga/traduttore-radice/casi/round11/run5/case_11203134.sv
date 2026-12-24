module case_11203134(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, output logic [2:0] c0, output logic [2:0] c1, output [3:0] y);
 logic [2:0] a0 [4];
 logic [1:0] p0 = 2; initial p0 = 0;
 always @(posedge clk) p0 <= d[1:0];
 logic [2:0] a1 [2]; initial begin a1[1] = 3'd4; end
 always @(posedge clk) if (en[1]) a1[ad[0]] <= d;
 logic [1:0] p1 = 2; initial p1 = 3;
 always @(posedge clk) p1 <= p1 + 1;
 wire w0 = (^a1[0] ^ (a0[ad] > 2));
 wire w1 = (p0[1] & (a0[ad] > 2));
 wire w2 = (a1[p1[0]] == 0);
 logic l0; always_latch if (w2) l0 = (a0[p0] > 6);
 logic [2:0] k0 = 4; assign c0 = k0;
 always @(posedge w0) k0 <= k0 + 3;
 logic [2:0] k1 = 6; assign c1 = k1;
 always @(w2) k1 <= k1 + 3;
 assign y = {l0, w0, l0, w1};
endmodule
