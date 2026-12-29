module t2 #(parameter N=64)(input logic [N-1:0][15:0] d, input logic [N-1:0][5:0] s, input logic [N-1:0] v, output logic [N-1:0][15:0] q, output logic [N-1:0] c);
 always_comb begin q='0; c='0; for (int i=0;i<N;i++) if (v[i]) begin if (q[s[i]]!='0) c[s[i]]=1; q[s[i]]|=d[i]; end end
endmodule
