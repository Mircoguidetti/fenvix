module t(input [3:0] a, output reg [1:0] q);
always_comb casez (a) 4'b1x0?: q = 1; 4'b100?: q = 2; default: q = 0; endcase
endmodule
