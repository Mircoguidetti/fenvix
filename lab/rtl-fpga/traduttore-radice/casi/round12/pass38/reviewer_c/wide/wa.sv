module wa #(parameter N=66)(input logic clk, input logic [N-1:0] rq, input logic [6:0] s, output logic [N-1:0] g, output logic p);
  logic k [N+1]; assign k[0] = 1; for (genvar i=0;i<N;i++) begin assign g[i] = rq[i] & k[i]; assign k[i+1] = k[i] & ~rq[i]; end assign p = k[s]; endmodule
