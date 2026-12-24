//clk mx32 clk=2
module mx32 #(parameter N=32)(input clk, rst_n, input [N-1:0] al, rq, output logic [N-1:0] gnt); logic [N-1:0][N-1:0] ag; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ag <= '0; else for (int i=0;i<N;i++) for (int j=0;j<N;j++) if (i!=j) begin if (al[i]) ag[i][j] <= 0; if (al[j] && !al[i]) ag[i][j] <= 1; end
  always_comb for (int i=0;i<N;i++) begin gnt[i] = rq[i]; for (int j=0;j<N;j++) if (rq[j] && ag[i][j]) gnt[i] = 0; end endmodule
