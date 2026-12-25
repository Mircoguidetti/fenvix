module t(input clk, input [1:0] i, input [7:0] d, input [3:0] we, output logic [31:0] m, output logic [7:0] y); // one column per process, and a process that reads the whole
 for (genvar b=0;b<2;b++) always_comb begin for (int r=0;r<4;r++) m[r*8+b*4+:4]=4'(r); if (we[b]) m[{i,1'(b),2'b0}+:4] = d[b*4+:4]; end
 assign y = m[{i,3'b0}+:8];
endmodule
