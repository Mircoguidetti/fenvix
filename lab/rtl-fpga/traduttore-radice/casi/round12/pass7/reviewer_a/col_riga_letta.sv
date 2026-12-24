module t(input clk, input [1:0] j, input [3:0] we, input [31:0] d, output [31:0] y);
 logic [3:0][7:0] n;          // each block writes its own row, whole, then reads one of its own bits
 for (genvar g=0; g<4; g++) always_comb begin n[g] = d[g*8 +: 8]; if (n[g][7]) n[g][j] = we[g]; end
 assign y = n;
endmodule
