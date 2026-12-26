// gc3 gen case width mix unsigned
module t(input [7:0] a, output [31:0] g, h); localparam signed [3:0] K = -1; case (K) 5'd15: assign g = 1; -1: assign g = 3; default: assign g = 2; endcase assign h = 1; endmodule
