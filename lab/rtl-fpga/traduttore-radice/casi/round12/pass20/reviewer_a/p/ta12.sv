
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam int T [2][3] = '{'{1, 2, 3}, '{4, 5, 6}}; assign o = T[c][a[0]] + T[!c][2][1:0]; assign e = (c ? 4 : 1) + a[0] + (c ? 3 : 2);
endmodule
