module t(input signed [3:0] x, input [7:0] u, output reg q);
always_comb case (u) x**2: q = 1; default: q = 0; endcase
endmodule
