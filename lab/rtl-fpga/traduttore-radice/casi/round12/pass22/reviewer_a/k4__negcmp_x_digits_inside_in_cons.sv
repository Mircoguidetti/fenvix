// negcmp x digits inside in const fn w/ array
module t(input [7:0] a, output [31:0] g, h); function automatic logic f(input logic [3:0] x); logic [3:0] v [2]; v = '{4'b1x00, 4'd1}; return x inside {v}; endfunction localparam P = f(12); assign g = P; assign h = 1; endmodule
