// cx5 casez generate
module t(input [7:0] a, output [31:0] g, h); parameter [3:0] X = 4'b1100; generate casez (X) 4'b1???: assign g = 1; default: assign g = 3; endcase endgenerate assign h = 1; endmodule
