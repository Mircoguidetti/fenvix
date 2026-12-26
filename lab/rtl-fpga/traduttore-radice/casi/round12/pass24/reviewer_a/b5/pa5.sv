module pa5(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
wire [7:0] y; genvar i; for (i = 0; i < 8; i++) begin assign y[i] = t > i - 3; end wire [7:0] z; for (genvar j = 0; j < 8; j++) begin localparam signed [7:0] K = j - 3; assign z[j] = t > K; end assign e1 = y != z; assign e2 = (a == '1) != (a == 8'hff); assign e3 = ((a + b) >> 1) != 8'(({1'b0, a} + b) >> 1) & 0; wire [7:0] q = '1 >> 1; assign e4 = q != 8'h7f; wire [8:0] c = {a + b} ; assign e5 = c[8]; assign o = 0;
endmodule
