module t3 #(parameter N=256)(input logic clk, input logic [N-1:0] v, input logic [N-1:0][15:0] d, output logic [N-1:0][15:0] q, output logic [8:0] n);
 // compattatore (sparse): sposta gli elementi validi in basso
 logic [N-1:0][15:0] t; logic [8:0] k; always_comb begin t='0; k='0; for (int i=0;i<N;i++) if (v[i]) begin t[k[7:0]]=d[i]; k=k+1; end end always_ff @(posedge clk) begin q<=t; n<=k; end
endmodule
