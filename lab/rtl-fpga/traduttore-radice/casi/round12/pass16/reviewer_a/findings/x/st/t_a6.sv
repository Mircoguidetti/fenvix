module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_a6(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic [1:0] q = 2; always_comb q = a[1:0]; wire g = q > 1; always_ff @(negedge g) o <= o + 1; endmodule
