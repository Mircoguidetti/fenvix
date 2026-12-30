module alloc(input clk, rst_n, input [3:0] rq, input fv, input [4:0] fi, output logic [3:0][4:0] ix, output logic [3:0] ok, output logic [31:0] fr);
 logic [31:0] f; always_comb begin f=fr; ix='0; ok='0; for (int p=0;p<4;p++) if (rq[p]) for (int i=0;i<32;i++) if (f[i]) begin ix[p]=5'(i); ok[p]=1; f[i]=0; break; end if (fv) f[fi]=1; end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) fr<='1; else fr<=f; endmodule
