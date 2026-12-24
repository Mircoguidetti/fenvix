module case_11200714(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, output logic [2:0] c0, output logic [2:0] c1, output [3:0] y);
 localparam logic [3:0] a0 [4] = '{4'd0, 4'd8, 4'd1, 4'd3};
 logic [1:0] p0 = 1;
 always @(posedge clk) p0 <= ad;
 localparam logic [2:0] t1 [4] = '{3'd5, 3'd0, 3'd2, 3'd4}; logic [2:0] a1 [4]; initial for (int i=0; i<4; i++) a1[i] = t1[i] + 1;
 always @(posedge clk) if (en[1]) a1[ad[1:0]] <= d;
 logic [1:0] p1 = 0; initial p1 = 3;
 always @(posedge clk) p1 <= ad;
 logic w0; always_comb w0 = ((a1[p1] > 6) | ~(a1[3][2]));
 wire w1 = !p0[0];
 logic w2; always_comb w2 = !(a1[p1] > 6);
 logic [2:0] k0 = 7; assign c0 = k0;
 always @(w0) k0 <= k0 + 3;
 logic [2:0] k1; assign c1 = k1;
 always @(p0[0]) k1 <= k1 + 3;
 assign y = {w1, w1, w2, w1};
endmodule
