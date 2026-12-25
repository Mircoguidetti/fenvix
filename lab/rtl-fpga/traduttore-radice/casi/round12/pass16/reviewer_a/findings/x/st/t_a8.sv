module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_a8(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic q = 1; always_comb if (a[0]) q = a[1]; else q = 0; wire w1 = q; wire w2 = ~w1; wire g = ~w2 | clk; always_ff @(negedge g) o <= o + 1; endmodule
