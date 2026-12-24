module case_11203521(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, output logic [2:0] c0, output logic [2:0] c1, output [3:0] y);
 logic [0:0] a0 [4];
 logic [1:0] p0 = 0;
 always @(posedge clk) p0 <= p0 + 1;
 logic [2:0] a1 [2]; initial begin a1[0] = 3'd5; a1[1] = 3'd5; end
 always @(posedge clk) if (en[1]) a1[ad[0]] <= d;
 logic [1:0] p1 = 1; initial p1 = 0;
 always @(posedge clk) p1 <= ad;
 logic [0:0] a2 [2] = '{1'd1, 1'd0};
 logic [1:0] p2;
 always @(posedge clk) p2 <= ad;
 logic w0; always_comb w0 = !p2[0];
 wire w1 = !(a1[p1[0]] > 4);
 logic w2; always_comb w2 = !(a1[p1[0]] > 4);
 logic [2:0] k0 = 7; assign c0 = k0;
 always @(w1) k0 <= k0 + 1;
 logic [2:0] k1; assign c1 = k1;
 always @(a0[p0][0]) k1 <= k1 + 1;
 assign y = {w0, w1, w0, w0};
endmodule
