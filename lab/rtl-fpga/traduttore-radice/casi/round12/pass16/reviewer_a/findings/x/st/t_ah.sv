module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_ah(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic q; initial begin q = 0; q = 1; end always_comb q = a[0]; wire g = q; always_ff @(negedge g or posedge clk) o <= o + 1; endmodule
