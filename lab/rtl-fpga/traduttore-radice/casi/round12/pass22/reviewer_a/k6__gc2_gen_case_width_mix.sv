// gc2 gen case width mix
module t(input [7:0] a, output [31:0] g, h); localparam signed [3:0] K = -1; case (K) 15: assign g = 1; -1: assign g = 3; default: assign g = 2; endcase assign h = 3; endmodule
