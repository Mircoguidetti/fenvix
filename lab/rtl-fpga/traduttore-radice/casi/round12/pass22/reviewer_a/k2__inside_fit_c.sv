// inside_fit_c
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [2:0] x); return x inside {[4:8]}; endfunction localparam logic [31:0] P = f(5); assign g = P; assign h = 1; endmodule
