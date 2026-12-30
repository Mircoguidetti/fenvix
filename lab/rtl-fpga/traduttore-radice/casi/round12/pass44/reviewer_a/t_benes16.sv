module benes(input clk, input [3:0][15:0] ctl, input [15:0][15:0] d, output logic [15:0][15:0] q);
 logic [4:0][15:0][15:0] x; always_comb begin x='0; x[0]=d; for (int s=0;s<4;s++) for (int i=0;i<16;i++) x[s+1][i] = ctl[s][i] ? x[s][i^(1<<s)] : x[s][i]; end always_ff @(posedge clk) q<=x[4]; endmodule
