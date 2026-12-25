module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_ae(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic k = 1; wire g = k; logic h; always_comb h = ~g; always_ff @(negedge h) o <= o + 1; always_ff @(posedge clk) k <= a[0]; endmodule
