module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_a9(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic q; initial q = 1; always_latch if (!clk) q <= a[0]; wire r = q | a[7]; always_ff @(posedge clk or negedge r) if (!r) o <= 8'h55; else o <= o + a; endmodule
