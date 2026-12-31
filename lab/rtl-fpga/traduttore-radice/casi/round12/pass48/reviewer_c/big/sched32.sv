module t #(parameter NI = 32, NR = 16, NF = 3) (input logic clk, rst, input logic iv, input logic [3:0] rd, rs1, rs2, input logic [1:0] fu, input logic [NF-1:0] frdy, input logic [NF-1:0] fdone, input logic [NF-1:0][3:0] ftag, output logic irdy, output logic [NF-1:0] fv, output logic [NF-1:0][3:0] frd, output logic [NR-1:0] bsy);
  typedef struct packed { logic v; logic [3:0] rd; logic [1:0] fu; logic r1, r2; logic [3:0] s1, s2; } iq_t; iq_t q [NI], nq [NI]; logic [NR-1:0] b, nb; logic [NI-1:0][NI-1:0] dep, ndep; logic [NF-1:0] nfv; logic [NF-1:0][3:0] nfrd;
  always_comb begin nq = q; nb = b; ndep = dep; nfv = '0; nfrd = frd;
    for (int f = 0; f < NF; f++) if (fdone[f]) begin nb[ftag[f]] = 1'b0; for (int i = 0; i < NI; i++) begin if (nq[i].s1 == ftag[f]) nq[i].r1 = 1'b1; if (nq[i].s2 == ftag[f]) nq[i].r2 = 1'b1; end end
    for (int f = 0; f < NF; f++) if (frdy[f]) for (int i = 0; i < NI; i++) if (nq[i].v && nq[i].fu == f && nq[i].r1 && nq[i].r2 && !nfv[f] && ndep[i] == 0) begin nfv[f] = 1'b1; nfrd[f] = nq[i].rd; nq[i].v = 1'b0; for (int j = 0; j < NI; j++) ndep[j][i] = 1'b0; end
    irdy = 1'b0; for (int i = 0; i < NI; i++) if (!nq[i].v && !irdy && !(nb[rd])) begin irdy = 1'b1; if (iv) begin for (int j = 0; j < NI; j++) ndep[i][j] = nq[j].v && nq[j].fu == fu; nq[i] = '{v: 1'b1, rd: rd, fu: fu, r1: !nb[rs1], r2: !nb[rs2], s1: rs1, s2: rs2}; nb[rd] = 1'b1; end end end
  always_ff @(posedge clk) if (rst) begin q <= '{default: '0}; b <= '0; dep <= '0; fv <= '0; frd <= '0; end else begin q <= nq; b <= nb; dep <= ndep; fv <= nfv; frd <= nfrd; end
  assign bsy = b;
endmodule
