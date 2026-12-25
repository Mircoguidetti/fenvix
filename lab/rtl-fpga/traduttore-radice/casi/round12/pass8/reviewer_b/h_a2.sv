module t(input clk, input [1:0] i, input [7:0] d, input [3:0] we, output logic [31:0] m, output logic q); // columns written by 4 comb processes, latches in others
 for (genvar b=0;b<8;b++) always_latch if (we[b%4]) m[{i, 3'(b)}] = d[b];
 always_ff @(posedge clk) q <= ^m;
endmodule
