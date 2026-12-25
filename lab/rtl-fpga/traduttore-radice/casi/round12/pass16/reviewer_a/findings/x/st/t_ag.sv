module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_ag(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic [1:0] m [2]; initial m = '{2'b11, 2'b01}; always_ff @(posedge clk) m[a[0]] <= a[2:1]; wire g = m[a[3]][0]; always_ff @(negedge g) o <= o + 1; endmodule
