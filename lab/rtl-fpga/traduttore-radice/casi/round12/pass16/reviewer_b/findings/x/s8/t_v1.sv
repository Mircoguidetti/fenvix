module t_v1(input [1:0] c, input [3:0] d, output logic [3:0] q); initial q = 0; always @(posedge c) q <= q + d; endmodule //S c=0,d=1;c=2;c=3;c=1;c=2;c=1 //O q //W 0 0 1 1 1 2
