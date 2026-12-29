// 64 lanes with own 64 words of 32 bit, common address, in one array
module g4 #(parameter L=64,D=64)(input clk, input [L-1:0] we, input [5:0] wa, ra, input [L-1:0][31:0] wd, output logic [L-1:0][31:0] rd);
 logic [31:0] m [L][D];
 for (genvar i=0;i<L;i++) always_ff @(posedge clk) begin if (we[i]) m[i][wa]<=wd[i]; rd[i]<=m[i][ra]; end
endmodule
