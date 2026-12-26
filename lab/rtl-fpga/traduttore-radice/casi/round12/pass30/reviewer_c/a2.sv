module q #(parameter logic X = 0)(output [15:0] y); localparam int L = X ? 8 : 12; assign y = L; endmodule
module a2(output [15:0] y, z); q #(1'bx) u(y); q v(z); endmodule
