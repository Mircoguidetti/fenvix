module t(input clk, input [3:0] d, input [2:0] s, output logic [3:0] q [0:3]);
 always_ff @(posedge clk) for (int i=0;i<4;i++) if (i>0) q[i] <= q[i-1]; else q[i] <= d;
endmodule
