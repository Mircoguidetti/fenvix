module u(input [7:0] p, output [7:0] q); assign q = p; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [3:0] x, y; u i(.p(a), .q({x, y})); assign o = {y, x}; assign e = {a[3:0], a[7:4]};
endmodule
