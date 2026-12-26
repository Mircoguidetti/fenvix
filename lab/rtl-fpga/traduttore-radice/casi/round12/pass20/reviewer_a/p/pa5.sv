
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [3:0][0:7] m; always_comb begin m = 0; m[a[1:0]][b[2:0]] = 1; end assign o = m; assign e = 32'd1 << (a[1:0] * 8 + 7 - b[2:0]);
endmodule
