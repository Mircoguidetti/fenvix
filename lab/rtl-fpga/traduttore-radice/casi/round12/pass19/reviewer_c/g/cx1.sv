module t(input [3:0] a, output reg [1:0] q);
always_comb case (a) 4'b1x0x: q = 1; 4'b1000: q = 2; default: q = 0; endcase
endmodule
