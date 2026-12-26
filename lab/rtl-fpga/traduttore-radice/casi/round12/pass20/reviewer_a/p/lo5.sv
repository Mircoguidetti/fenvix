
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
integer i; logic [7:0] x; always_comb begin x = 0; for (i = 0; i < 8; i = i + 1) if (a[i]) x = x + 1; x = x + i; end assign o = x; assign e = 8 + $countones(a);
endmodule
