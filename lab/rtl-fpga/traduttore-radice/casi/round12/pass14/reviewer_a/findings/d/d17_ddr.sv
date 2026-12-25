module t(input clk, input [7:0] a, output [7:0] o); logic [7:0] p,n; always_ff @(posedge clk) p <= a; always_ff @(negedge clk) n <= a; assign o = clk ? p : n; endmodule
