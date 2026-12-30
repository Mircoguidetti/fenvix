module benesin(input clk, input [3:0][15:0] ctl, input [15:0][15:0] d, output logic [15:0][15:0] q);
 logic [15:0][15:0] x; logic [15:0] t; always_comb begin x=d; t='0; for (int s=0;s<4;s++) for (int i=0;i<16;i++) if (i < (i^(1<<s)) && ctl[s][i]) begin t=x[i]; x[i]=x[i^(1<<s)]; x[i^(1<<s)]=t; end end always_ff @(posedge clk) q<=x; endmodule
