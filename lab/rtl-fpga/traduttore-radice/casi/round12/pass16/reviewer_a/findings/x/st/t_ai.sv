module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_ai(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; wire [7:0] w = {8{a[0]}}; logic [7:0] q = '1; always_comb q = w; wire g = ^q[2:0]; always_ff @(negedge g) o <= o + 1; endmodule
