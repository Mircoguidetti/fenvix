module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_a5(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic q = 1; always_latch if (clk) q = a[0]; wire g = q ^ q2; logic q2 = 0; always_ff @(posedge clk) q2 <= a[1]; always_ff @(negedge g) o <= o + 1; endmodule
