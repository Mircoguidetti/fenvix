
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [3:0] m [-1:2]; always_comb begin m[-1] = a; m[0] = b; m[1] = s; m[2] = q; end logic signed [2:0] k; assign k = $signed({1'b0, b[1:0]}) - 3'sd1; assign o = m[k]; assign e = b[1:0] == 0 ? a[3:0] : b[1:0] == 1 ? b[3:0] : b[1:0] == 2 ? s[3:0] : q[3:0];
endmodule
