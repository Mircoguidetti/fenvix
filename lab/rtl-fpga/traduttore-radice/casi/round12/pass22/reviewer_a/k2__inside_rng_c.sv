// inside_rng_c
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [31:0] x); logic signed [3:0] s; s = x; return s inside {[4'd10:4'd15]}; endfunction localparam logic [31:0] P = f(12); assign g = P; assign h = 1; endmodule
