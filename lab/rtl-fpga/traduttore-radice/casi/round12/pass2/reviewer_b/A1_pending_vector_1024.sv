//clk vb clk=2
module vb #(parameter N=1024)(input clk, rst_n, input [N-1:0] set, clr, output logic [N-1:0] busy); always_ff @(posedge clk or negedge rst_n) if (!rst_n) busy <= 0; else for (int i=0;i<N;i++) begin if (set[i]) busy[i] <= 1; if (clr[i]) busy[i] <= 0; end endmodule
