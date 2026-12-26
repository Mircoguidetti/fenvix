
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [31:0] x; always_comb begin x = 'x; case (a[1:0]) 0: x = a; 1: x = b; default: x = 7; endcase end assign o = x; assign e = a[1:0] == 0 ? a : a[1:0] == 1 ? b : 7;
endmodule
