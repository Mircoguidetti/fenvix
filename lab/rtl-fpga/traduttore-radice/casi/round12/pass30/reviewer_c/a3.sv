module q #(parameter int I = 0, parameter logic [8:1] R = '0)(output [15:0] y); localparam int L = R[I] ? 8 : 12; assign y = L; endmodule
module a3(output [15:0] y, z); q #(1) u(y); q v(z); endmodule
