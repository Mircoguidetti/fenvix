module t #(parameter N=32)(input logic clk, rst_n, input logic [N-1:0] al, fr, rq, output logic [N-1:0] g);
 logic [N-1:0][N-1:0] older;
 for (genvar i=0;i<N;i++) begin : r for (genvar j=0;j<N;j++) begin : c
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) older[i][j] <= 1'b0; else if (al[i]) older[i][j] <= 1'b0; else if (al[j] || fr[j]) older[i][j] <= al[j];
 end assign g[i] = rq[i] & ~|(rq & older[i]); end
endmodule
