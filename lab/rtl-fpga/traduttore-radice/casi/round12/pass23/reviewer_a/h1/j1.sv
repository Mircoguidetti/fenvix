//# j1
module c #(parameter T = 0)(output [63:0] o); assign o = T; endmodule
module t(input clk, input [7:0] a, output [255:0] o); parameter A = 4, B = 5; localparam T = {A, B}; localparam [63:0] U = {A, B}; localparam V = {2{A}}; c #({A, B}) u(o[127:64]); assign o[63:0] = T; assign o[191:128] = U; assign o[255:192] = V + a; endmodule
