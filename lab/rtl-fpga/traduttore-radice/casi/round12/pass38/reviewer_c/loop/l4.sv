module l4 #(parameter N=8)(input logic clk, rst_n, input logic [N-1:0] req, output logic [N-1:0] gnt, output logic [2:0] id);
  logic [N-1:0] pr; logic [2*N:0] c; logic [2*N-1:0] g; assign c[0] = 1'b0; for (genvar i=0;i<2*N;i++) begin assign g[i] = req[i%N] & (c[i] | (i<N && pr[i%N])); assign c[i+1] = ~req[i%N] & (c[i] | (i<N && pr[i%N])); end
  assign gnt = g[N-1:0] | g[2*N-1:N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pr <= 1; else if (|gnt) pr <= {gnt[N-2:0], gnt[N-1]}; always_comb begin id = 0; for (int i=0;i<N;i++) if (gnt[i]) id = 3'(i); end endmodule
