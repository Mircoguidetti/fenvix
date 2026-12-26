
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [95:0] x; assign x = {w, a, b, s, q, w}; assign o = x[95 - a[5:0] -: 32]; assign e = 32'(x >> (64 - a[5:0]));
endmodule
