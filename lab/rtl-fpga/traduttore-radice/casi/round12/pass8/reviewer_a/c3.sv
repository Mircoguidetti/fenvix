module c3(input clk, input [1:0] i, j, input [31:0] d, input [3:0] we, output logic [31:0] y, z);
 logic [3:0][3:0][7:0] m; for (genvar b=0;b<4;b++) always_ff @(posedge clk) begin if (we[b]) m[i][b][3:0] <= d[b*8 +: 4]; if (we[3-b]) m[j][b][7:4] <= d[b*8+4 +: 4]; end
 assign y = m[j]; assign z = m[i] ^ m[3-j];
endmodule
