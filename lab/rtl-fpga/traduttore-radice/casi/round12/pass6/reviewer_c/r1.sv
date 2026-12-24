module r1 #(parameter N=4)(input [N-1:0] valid, input [N-1:0][1:0] dest, output logic [N-1:0][N-1:0] req, output logic [N-1:0] any);
  for (genvar g=0; g<N; g++) begin : m
    always_comb begin req[g] = '0; req[g][dest[g]] = valid[g]; end
  end
  always_comb begin any = '0; for (int i=0;i<N;i++) any |= req[i]; end
endmodule
