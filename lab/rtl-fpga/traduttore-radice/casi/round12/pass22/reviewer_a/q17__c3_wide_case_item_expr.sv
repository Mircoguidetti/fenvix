// c3 wide case item expr
module t(input [39:0] a, output logic [7:0] g, h); always_comb case (a[33:0]) 34'h2_0000_0001: g = 1; 1: g = 2; '1: g = 3; -1: g = 4; default: g = 5; endcase assign h = a[33:0] == 34'h200000001 ? 1 : a[33:0] == 1 ? 2 : &a[33:0] ? 3 : 5; endmodule
