// foreach packed in const
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input logic [7:0] x); f = 0; foreach (x[i]) f = f * 2 + x[i] * i; endfunction localparam P = f(8'h93); assign g = P; assign h = ((((((7*2+0)*2+0)*2+4)*2+0)*2+0)*2+1)*2; endmodule
