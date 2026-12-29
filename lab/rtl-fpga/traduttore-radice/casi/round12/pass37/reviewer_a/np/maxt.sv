module maxt #(parameter N=16)(input logic clk, input logic signed [N-1:0][7:0] x, input logic [N-1:0] en, output logic signed [7:0] m, output logic [3:0] i);
 typedef struct packed {logic v; logic [3:0] i; logic signed [7:0] d;} e_t; e_t t[2*N-1];
 for (genvar k=0;k<N;k++) assign t[N-1+k]='{en[k],4'(k),x[k]};
 for (genvar k=0;k<N-1;k++) always_comb if (t[2*k+1].v && (!t[2*k+2].v || t[2*k+1].d>=t[2*k+2].d)) t[k]=t[2*k+1]; else t[k]=t[2*k+2];
 always_ff @(posedge clk) begin m<=t[0].d; i<=t[0].i; end
endmodule
