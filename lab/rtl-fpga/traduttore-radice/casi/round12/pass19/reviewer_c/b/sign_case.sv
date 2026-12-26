module t(input signed [3:0] x, input [7:0] u, output reg q, output r);
always_comb case (x) u: q = 1; default: q = 0; endcase
assign r = x == u;
endmodule
