module t4_20(input clk, input [8:0] a, input [7:0] d, input r, w, output logic [7:0] q, q2);
 logic [7:0] m [2][20];
 for (genvar g = 0; g < 2; g++) always @(posedge clk) begin if (r) m[g] = '{default: d + g}; if (w) m[g][a % 20] = 8'h33; if (r & w) m[1-g][0] <= 7; end
 always_ff @(negedge clk) begin q <= m[0][a % 20]; q2 <= m[1][a % 20]; end
endmodule
