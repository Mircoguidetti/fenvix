// gc3r runtime
module t(input [7:0] a, output logic [31:0] g, h); wire signed [3:0] K = a; always_comb case (K) 5'd15: g = 1; -1: g = 3; default: g = 2; endcase assign h = a[3:0] == 15 ? 1 : 2; endmodule
