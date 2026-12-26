// we4 casez with localparam items
module t(input [7:0] a, output [31:0] g, h); localparam [3:0] K = 4'b1???; function automatic int f(input logic [3:0] x); casez (x) K: f = 1; default: f = 3; endcase endfunction localparam P = f(4'b1100); assign g = P; assign h = 1; endmodule
