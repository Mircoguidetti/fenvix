module case_11203984(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, output logic [2:0] c0, output logic [2:0] c1, output logic [2:0] c2, output [3:0] y);
 logic [2:0] a0 [4]; initial begin a0[2] = 3'd1; a0[3] = 3'd6; end
 always @(posedge clk) if (en[0]) a0[ad[1:0]] <= d;
 logic [1:0] p0;
 always @(posedge clk) p0 <= d[1:0];
 localparam logic [3:0] t1 [2] = '{4'd15, 4'd13}; logic [3:0] a1 [2]; initial for (int i=0; i<2; i++) a1[i] = t1[i] ;
 logic [1:0] p1 = 1;
 always @(posedge clk) p1 <= ad;
 wire w0 = (p0[1] & a0[p0][0]);
 logic w1; always_comb w1 = p0[1];
 logic w2; always_comb w2 = (a1[1] == 0);
 logic [2:0] k0 = 1; assign c0 = k0;
 always @(posedge p0[1] or negedge w2) if (!w2) k0 <= 7; else k0 <= k0 + 1;
 logic [2:0] k1; assign c1 = k1;
 always @(posedge w0) k1 <= k1 + 3;
 logic [2:0] k2; assign c2 = k2;
 always @(posedge w1 or posedge w0) if (w0) k2 <= 2; else k2 <= k2 + 1;
 assign y = {w1, w1, w1, w1};
endmodule
