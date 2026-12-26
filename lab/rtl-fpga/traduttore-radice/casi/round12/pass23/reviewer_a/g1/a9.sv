//# a9
module c #(parameter integer P = 3, parameter [7:0] Q = 300, parameter R = 3.7)(output logic [63:0] o); localparam integer I = R; assign o = {P, Q, I[7:0]}; endmodule
module t(input clk, input [15:0] a, output [191:0] o, output [15:0] p); c u(o[63:0]); c #(4'hf, -1, 2) v(o[127:64]); c #(4'shf, 9'h1ff, 5.5) w(o[191:128]); assign p = a; endmodule
