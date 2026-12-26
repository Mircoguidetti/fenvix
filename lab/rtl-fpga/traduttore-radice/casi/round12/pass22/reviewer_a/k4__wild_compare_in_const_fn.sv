// wild compare in const fn
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input logic [3:0] x); casex (x) 4'b1x0x: return 1; 4'bx1zz: return 2; default: return 3; endcase endfunction localparam P = f(4'b1100), Q = f(4'b0111), R = f(4'b0011); assign g = {P[3:0], Q[3:0], R[3:0]}; assign h = 12'h123; endmodule
