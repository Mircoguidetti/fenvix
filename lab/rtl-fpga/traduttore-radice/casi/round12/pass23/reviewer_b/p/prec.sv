module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={a & b == 0, a | b & 8'hf ^ sa, a << 1 + 1, -a ** 2, !a == b, ~a + 1 == -a}; assign r={{31'd0,1'b0}|32'(a&(b==0)) , 8'(a|((b&8'hf)^sa)), 8'(a<<2), 8'((-a)**2), (!a)==b, 1'b0} | 1'(0);

endmodule
