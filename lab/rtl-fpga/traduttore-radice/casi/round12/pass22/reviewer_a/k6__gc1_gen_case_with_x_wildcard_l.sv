// gc1 gen case with x wildcard-like
module t(input [7:0] a, output [31:0] g, h); localparam [3:0] K = 4'b1010; case (K) 4'b10??: assign g = 1; default: assign g = 2; endcase assign h = 2; endmodule
