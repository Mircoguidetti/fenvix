module t(input clk, input signed [31:0] a, b, input signed [63:0] c,d, input s, output logic [31:0] q,m, output logic [63:0] q6,m6);
 wire signed [31:0] aa = s ? 32'sh80000000 : a, bb = s ? -1 : b;
 wire signed [63:0] cc = s ? 64'sh8000000000000000 : c, dd = s ? -1 : d;
 always_comb begin q=aa/bb; m=aa%bb; q6=cc/dd; m6=cc%dd; end
endmodule
