module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_an(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic e = 1; always_ff @(negedge clk) e <= a[0]; wire g = ~clk & e; always_ff @(posedge g) o <= o + 1; endmodule
