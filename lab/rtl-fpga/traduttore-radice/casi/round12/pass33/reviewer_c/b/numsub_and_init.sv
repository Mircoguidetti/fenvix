module q(input clk, input [3:0] d, input [3:0] w, output [3:0] o); logic [3:0] r; initial r = w;  always_ff @(posedge clk) if (d == 4) r <= d; assign o = r; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); wire [3:0] w = (d & 4'd0) | 4'd5; q u(.*); always_ff @(posedge clk) n <= n + o; endmodule
