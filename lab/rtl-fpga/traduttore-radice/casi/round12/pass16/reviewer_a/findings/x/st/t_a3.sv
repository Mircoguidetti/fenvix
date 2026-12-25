module sub(input x, output y); logic z = 1; always_comb z = x; assign y = z; endmodule
module t_a3(input clk, input [7:0] a, output logic [7:0] o); initial o = 9; struct packed {logic x; logic [2:0] y;} s = 4'hf; always_latch if (!clk) s.x = a[0]; always_latch if (!clk) s.y = a[3:1]; wire r = s.x & s.y[1]; always_ff @(posedge clk or negedge r) if (!r) o <= 8'h55; else o <= o + a; endmodule
