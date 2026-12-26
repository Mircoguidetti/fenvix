// casein_enum signed ranges mixture runtime-less
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input logic signed [3:0] x); case (x) inside 5'd15: return 1; default: return 0; endcase endfunction localparam P = f(-1); assign g = P; assign h = 0; endmodule
