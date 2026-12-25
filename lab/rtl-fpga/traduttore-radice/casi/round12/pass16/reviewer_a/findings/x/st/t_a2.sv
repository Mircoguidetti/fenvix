module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_a2(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic m [2] = '{1, 1}; always_comb begin m[0] = a[0]; m[1] = a[1]; end wire r = m[a[2]]; always_ff @(posedge clk or negedge r) if (!r) o <= 8'h55; else o <= o + a; endmodule
