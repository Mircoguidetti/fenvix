// cx3 casex with ?
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input logic [3:0] x); casex (x) 4'b1???: f = 1; default: f = 3; endcase endfunction localparam P = f(4'b1100); assign g = P; assign h = 1; endmodule
