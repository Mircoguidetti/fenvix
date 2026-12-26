module t4_300(input clk, input [8:0] a, input [7:0] d, input r, w, output logic [7:0] q, q2);
 logic [7:0] m [2][300];
 for (genvar g = 0; g < 2; g++) always @(posedge clk) begin if (r) m[g] = '{default: d + g}; if (w) m[g][a % 300] = 8'h33; if (r & w) m[1-g][0] <= 7; end
 always_ff @(negedge clk) begin q <= m[0][a % 300]; q2 <= m[1][a % 300]; end
endmodule
