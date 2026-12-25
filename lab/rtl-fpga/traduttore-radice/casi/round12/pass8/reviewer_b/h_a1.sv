module t(input clk, input [1:0] i, input [7:0] d, input [1:0] j, output logic [31:0] m, output logic [31:0] n); // column in logic at varying rows, plus a wrap
 always_comb begin m = 0; m[{i,3'd0} +: 4] = d[3:0]; end
 always_comb begin n[7:0] = 8'h11; for (int r=1;r<4;r++) n[r*8+:8]=0; if (d[7]) n[{j,3'b100} +: 4] = d[3:0]; end
endmodule
