
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [31:0] m; always_comb begin m = 0; m[a[4:0]] = 1; end assign o = m - 1; assign e = (33'd1 << a[4:0]) - 1;
endmodule
