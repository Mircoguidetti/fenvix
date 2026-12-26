
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; always_comb begin y = 0; for (int i = 7; i >= 0; i--) if (a[i]) y = 1 << i; end assign o = y; assign e = a & -a;
endmodule
