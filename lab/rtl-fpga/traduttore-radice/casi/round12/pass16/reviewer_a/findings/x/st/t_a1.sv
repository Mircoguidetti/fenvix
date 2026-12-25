module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_a1(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; logic [3:0] m [2]; initial begin m[0] = 4'hf; m[1] = 4'h3; end always_latch if (!clk) m[a[0]] = a[3:0]; wire r = m[1][1]; always_ff @(posedge clk or negedge r) if (!r) o <= 8'h55; else o <= o + a; endmodule
