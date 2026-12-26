
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_comb begin x = a; x -= s + 1; x *= 3; o = x; end wire [7:0] z = (a - s - 8'd1) * 8'd3; assign e = z;
endmodule
