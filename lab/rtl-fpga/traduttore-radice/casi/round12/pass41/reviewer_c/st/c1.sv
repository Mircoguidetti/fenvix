module c1(input clk, input [3:0] a, b, output logic [4:0] s); logic [4:0] c; assign c[0] = 0; for (genvar i = 0; i < 4; i++) begin fa f(.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1])); end assign s[4] = c[4]; endmodule
module fa(input a, b, ci, output s, co); assign {co, s} = a + b + ci; endmodule
