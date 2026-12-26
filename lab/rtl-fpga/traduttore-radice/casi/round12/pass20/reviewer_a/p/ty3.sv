
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
byte x; shortint y; longint z; assign x = a; assign y = {b, a}; assign z = $signed(w); assign o = x + y + z[63:32]; assign e = {{24{a[7]}}, a} + {{16{b[7]}}, b, a} + {32{w[31]}};
endmodule
