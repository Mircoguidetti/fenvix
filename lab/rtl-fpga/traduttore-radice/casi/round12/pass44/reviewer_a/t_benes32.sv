module benes(input clk, input [4:0][31:0] ctl, input [31:0][15:0] d, output logic [31:0][15:0] q);
 logic [5:0][31:0][15:0] x; always_comb begin x='0; x[0]=d; for (int s=0;s<5;s++) for (int i=0;i<32;i++) x[s+1][i] = ctl[s][i] ? x[s][i^(1<<s)] : x[s][i]; end always_ff @(posedge clk) q<=x[5]; endmodule
