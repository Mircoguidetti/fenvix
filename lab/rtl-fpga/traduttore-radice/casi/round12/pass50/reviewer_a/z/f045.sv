module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] m [0:1][0:1]; always_comb begin m = '{default:'0}; m[a[0]][a[1]] = a; y = m[1][0] | m[0][1]; end
endmodule
