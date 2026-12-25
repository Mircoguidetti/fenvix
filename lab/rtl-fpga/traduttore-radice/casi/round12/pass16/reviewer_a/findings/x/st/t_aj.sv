module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_aj(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; sub u(.x(a[0]), .y(g)); wire g; always_ff @(negedge g) o <= o + 1; endmodule
