//# p4
module t(input clk, input signed [79:0] a, b, input [7:0] s, output logic [79:0] o, p, output logic [7:0] q); assign o = a >>> s[5:0]; assign p = (a - b) >>> 1; assign q = {a < b, a >= b, $signed(a) > -1, a == b, a[79:70] < b[79:70], -a < b, a <<< 3 > b, a > $signed(s)}; endmodule
