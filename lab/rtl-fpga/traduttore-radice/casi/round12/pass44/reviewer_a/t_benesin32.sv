module benesin(input clk, input [4:0][31:0] ctl, input [31:0][15:0] d, output logic [31:0][15:0] q);
 logic [31:0][15:0] x; logic [15:0] t; always_comb begin x=d; t='0; for (int s=0;s<5;s++) for (int i=0;i<32;i++) if (i < (i^(1<<s)) && ctl[s][i]) begin t=x[i]; x[i]=x[i^(1<<s)]; x[i^(1<<s)]=t; end end always_ff @(posedge clk) q<=x; endmodule
