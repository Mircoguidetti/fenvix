// ring of stations, slot 0 injected, wrap around; clock gate made of a register
module h4 #(parameter N=4)(input clk, rst_n, input [N-1:0] inj, input [N-1:0][9:0] id, input [N-1:0] pop, output logic [N-1:0][10:0] o, output logic [N-1:0] acc);
 logic [N:0][10:0] r; logic [N-1:0][10:0] n; assign r[0]=r[N]; logic ge; always_ff @(negedge clk or negedge rst_n) if(!rst_n) ge<=1; else ge<=|inj | (|{r[1][10],r[2][10],r[3][10],r[4][10]}); wire g=clk&ge;
 always_comb for (int i=0;i<N;i++) begin acc[i]=inj[i]&(~r[i][10]|pop[i]); n[i]= acc[i]?{1'b1,id[i]}: pop[i]?'0:r[i]; end
 for (genvar i=0;i<N;i++) always_ff @(posedge g or negedge rst_n) if(!rst_n) r[i+1]<='0; else r[i+1]<=n[i]; assign o=r[N:1];
endmodule
