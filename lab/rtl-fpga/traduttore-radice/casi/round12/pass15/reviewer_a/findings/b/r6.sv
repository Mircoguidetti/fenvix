module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [0:7][7:0] m; always_ff @(posedge clk) m[p+2] <= d; assign o=m[p]; endmodule
