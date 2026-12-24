module case_11201536(input clk, input [2:0] en, input [1:0] ad, input [3:0] d, output logic [2:0] c0, output logic [2:0] c1, output [3:0] y);
 logic [1:0] a0 [2];
 logic [1:0] p0 = 2;
 always @(posedge clk) p0 <= ad;
 logic [2:0] a1 [4]; initial begin a1[0] = 3'd0; a1[1] = 3'd6; a1[2] = 3'd3; a1[3] = 3'd2; end
 always @(posedge clk) if (en[1]) a1[ad[1:0]] <= d;
 logic [1:0] p1;
 always @(posedge clk) p1 <= d[1:0];
 localparam logic [3:0] t2 [4] = '{4'd2, 4'd4, 4'd12, 4'd4}; logic [3:0] a2 [4] = t2;
 logic [1:0] p2 = 2; initial p2 = 0;
 always @(posedge clk) p2 <= ad;
 logic w0; always_comb w0 = !p2[1];
 wire w1 = p2[1];
 logic w2; always_comb w2 = (p0[1] | ~(p2[1]));
 logic [2:0] k0 = 7; assign c0 = k0;
 always @(w1) k0 <= k0 + 1;
 logic [2:0] k1; assign c1 = k1;
 always @(negedge a1[ad][2]) k1 <= k1 + d;
 assign y = {w1, w2, w1, w0};
endmodule
