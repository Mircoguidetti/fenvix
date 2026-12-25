module t(input clk, input [2:0] i, input [7:0] d, input [3:0] we, output logic [31:0] m, output logic q); // position 8*i+4 goes past the end
 for (genvar b=0;b<8;b++) always_comb begin for (int r=0;r<4;r++) m[r*8+b]=1'b0; m[32'(i)*8+b] = d[b]; end
 always_ff @(posedge clk) q <= ^m;
endmodule
