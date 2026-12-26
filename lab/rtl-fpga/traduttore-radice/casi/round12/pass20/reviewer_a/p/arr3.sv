module u(input [31:0] z, output [7:0] y [3:0]); assign y[3] = z[31:24]; assign y[2] = z[23:16]; assign y[1] = z[15:8]; assign y[0] = z[7:0]; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x [0:3]; u u(w, x); assign o = {x[0], x[1], x[2], x[3]}; assign e = w;
endmodule
