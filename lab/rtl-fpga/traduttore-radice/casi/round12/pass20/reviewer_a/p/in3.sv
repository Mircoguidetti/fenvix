
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_comb begin x = a; x++; x <<= 1; x |= b; x %= 7; o = x; end wire [7:0] y = a + 1; wire [7:0] z = {y[6:0], 1'b0} | b; assign e = z % 7;
endmodule
