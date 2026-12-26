// we3 case inside in const fn
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input logic [3:0] x); case (x) inside 4'b1??0: f = 1; [1:3]: f = 2; default: f = 3; endcase endfunction localparam P = f(4'b1100); localparam Q = f(2); assign g = {P[3:0], Q[3:0]}; assign h = 8'h12; endmodule
