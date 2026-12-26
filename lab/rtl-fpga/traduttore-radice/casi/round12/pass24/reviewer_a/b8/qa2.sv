module qa2(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
logic [7:0] y; always_comb begin y = 0; for (int i = 0; i < 8; i++) begin : l static int k = 0; k++; if (k > 100000) y[i] = 1; else y[i] = a[i]; end end assign e1 = y != a; assign {e2,e3,e4,e5} = 0; assign o = y;
endmodule
