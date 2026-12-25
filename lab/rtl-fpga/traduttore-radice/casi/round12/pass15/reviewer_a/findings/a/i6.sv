module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; logic [31:0] n; assign n = p + 3; always_ff @(posedge clk) m[n] <= d; assign o=m[p]; endmodule
