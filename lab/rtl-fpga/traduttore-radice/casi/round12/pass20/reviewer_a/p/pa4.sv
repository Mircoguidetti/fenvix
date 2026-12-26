
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [4:35] m; always_comb begin m = 0; m[a[3:0] + 6'd4 +: 4] = b[3:0]; end assign o = m; assign e = 32'(b[3:0]) << (28 - a[3:0]);
endmodule
