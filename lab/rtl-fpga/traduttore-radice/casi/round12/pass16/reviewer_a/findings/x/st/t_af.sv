module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_af(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic q = 1; assign q2 = q; wire q2; always_latch if (~clk & a[1]) q = a[0]; always_ff @(posedge clk iff q2 or negedge q2) if (!q2) o <= 3; else o <= a; endmodule
