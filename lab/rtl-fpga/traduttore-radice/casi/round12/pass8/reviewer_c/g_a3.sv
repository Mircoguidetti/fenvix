module t(input clk, input [2:0] i, input [2:0] k, input [7:0] d, input e, output [31:0] w, output logic [31:0] q);
 // each column of a table from its own always_comb, first default then one row; widths with a wrapping adder
 logic [3:0][7:0] t0; for (genvar g=0; g<8; g++) always_comb begin for (int r=0;r<4;r++) t0[r][g] = q[r*8+g]; t0[2'(i+1)][g] = d[g] ^ e; end assign w = t0; 
 always_ff @(posedge clk) if (e) q <= {q[23:0], d}; else q[8*2'(k + i) +: 8] <= t0[k[1:0]]; endmodule
