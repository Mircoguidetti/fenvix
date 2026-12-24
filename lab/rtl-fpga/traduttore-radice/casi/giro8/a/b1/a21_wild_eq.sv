module a21_wild_eq(input clk, input [3:0] a, output reg [2:0] q);
always @(posedge clk) q <= {a ==? 4'b1??0, a !=? 4'bx01x, a ==? 4'b1010};
endmodule
