module rr_arb #(parameter N=4)(input logic clk, rst_n, input logic [N-1:0] req, input logic adv, output logic [N-1:0] gnt);
  logic [N-1:0] mask, mreq, g1, g2; assign mreq = req & mask;
  assign g1 = mreq & (~mreq + 1'b1); assign g2 = req & -req; assign gnt = |mreq ? g1 : g2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) mask <= '1; else if (adv && |gnt) mask <= ~((gnt - 1'b1) | gnt);
endmodule
module xbar #(parameter N=4, M=4, W=32)(input logic clk, rst_n, input logic [N-1:0] iv, output logic [N-1:0] ir, input logic [N-1:0][$clog2(M)-1:0] dst, input logic [N-1:0][W-1:0] d,
   output logic [M-1:0] ov, input logic [M-1:0] ordy, output logic [M-1:0][W-1:0] q);
  logic [M-1:0][N-1:0] req, gnt; 
  for (genvar m=0;m<M;m++) begin : o
    for (genvar n=0;n<N;n++) assign req[m][n] = iv[n] && dst[n]==m;
    rr_arb #(N) a(.clk,.rst_n,.req(req[m]),.adv(ordy[m]),.gnt(gnt[m]));
    always_comb begin q[m] = '0; for (int n=0;n<N;n++) q[m] |= d[n] & {W{gnt[m][n]}}; end
    assign ov[m] = |req[m];
  end
  always_comb for (int n=0;n<N;n++) begin ir[n] = 1'b0; for (int m=0;m<M;m++) ir[n] |= gnt[m][n] & ordy[m]; end
endmodule
