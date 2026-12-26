module t(input [3:0] a, output reg [1:0] q);
always_comb case (1'b1) a[0]: q = 1; a[1] === 1'bx: q = 2; default: q = 0; endcase
endmodule
