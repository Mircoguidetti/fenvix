module u(.p(x), .q({k, m}), y); input [3:0] x; input k, m; output [31:0] y; assign y = {k, m, x}; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(.p(a[3:0]), .q({b[0], c}), .y(o)); assign e = {b[0], c, a[3:0]};
endmodule
