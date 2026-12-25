module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_aa(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic [7:0] c = 8'hff; always_ff @(posedge clk) c <= c + 1; wire g = &c; always_ff @(negedge g) o <= o + 1; endmodule
