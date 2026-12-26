//# j2
module c #(parameter [63:0] T = 0)(output [63:0] o); assign o = T; endmodule
module t(input clk, input [7:0] a, output [255:0] o); parameter A = 4, B = 5; c #({A, B}) u(o[127:64]); assign o[63:0] = {A, B}; localparam logic [1:0][31:0] U = {A, B}; assign o[191:128] = U; assign o[255:192] = {B, A} + a; endmodule
