module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] a [2], b [2]; assign b = a; always_ff @(posedge clk) a[d[0]] <= d; assign o = b[0] + b[1]; endmodule
