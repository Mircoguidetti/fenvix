module t(input clk, input [2:0] i, input [1:0] c, input [7:0] d, input e, output logic [31:0] q, output logic [31:0] w, output logic [7:0] o);
 // columns with overlapping widths near the end of a vector: 8 rows of 4 bits, a column of 3 bits starting at 2 spills on the next row
 always_comb begin w = q; w[i*4 + 2 +: 3] = d[2:0]; w[{i[1:0], 2'b01} + 4 +: 2] = d[4:3]; end
 always_ff @(posedge clk) begin q[i*4 + 3 -: 2] <= d[1:0]; if (e) q[{c, 3'd6} +: 4] <= d[7:4]; end assign o = w[8*c +: 8];
endmodule
