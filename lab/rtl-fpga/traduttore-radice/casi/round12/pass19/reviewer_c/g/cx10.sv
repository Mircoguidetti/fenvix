module t(input [3:0] a, output reg [1:0] q);
always_comb casex (a) 4'b1x0z: q = 1; 4'b1xx1: q = 2; default: q = 0; endcase
endmodule
