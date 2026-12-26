// idx4 mem neg
module t(input [7:0] a, input [31:0] s, output [7:0] g, h); logic [7:0] v [-2:1]; assign v[-2] = s[7:0]; assign v[-1] = s[15:8]; assign v[0] = s[23:16]; assign v[1] = s[31:24]; logic signed [1:0] i; assign i = a[1:0]; assign g = v[i]; assign h = s[8 * 2'(i + 2) +: 8]; endmodule
