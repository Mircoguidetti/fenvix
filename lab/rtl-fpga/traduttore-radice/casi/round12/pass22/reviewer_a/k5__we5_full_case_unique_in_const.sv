// we5 full case unique in const
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input logic [3:0] x); f = 9; unique casez (x) 4'b1???: f = 1; 4'b?1??: f = 2; endcase endfunction localparam P = f(4'b1100); localparam Q = f(1); assign g = {P[3:0], Q[3:0]}; assign h = 8'h19; endmodule
