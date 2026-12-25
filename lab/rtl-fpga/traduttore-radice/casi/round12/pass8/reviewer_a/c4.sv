module c4(input clk, input [1:0] i, j, input [31:0] d, input [3:0] we, output logic [31:0] y, z);
 logic [2:0][4:0][6:0] m; for (genvar b=0;b<5;b++) always_ff @(posedge clk) begin if (we[0]) m[i][b] <= d[b*5 +: 7]; end
 assign y = m[j]; assign z = m[i] ^ m[0];
endmodule
