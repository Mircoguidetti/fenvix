module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_ab(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic [7:0] c = 8'hff; always_ff @(posedge clk) c <= c + 1; wire g = &c; always_ff @(posedge g or negedge clk) o <= o + 1; endmodule
