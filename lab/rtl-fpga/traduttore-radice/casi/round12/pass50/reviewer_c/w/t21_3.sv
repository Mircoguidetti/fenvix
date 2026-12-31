`define SZ 3
// an FSM for each lane with enum, struct of context,  with always_ff and always_comb with defaults
module t21 #(parameter int N = `ifdef SZ `SZ `else 4 `endif) (input logic clk, rst_n, input logic [N-1:0] st, ack, input logic [N-1:0][15:0] len, output logic [N-1:0] rq, done, output logic [N-1:0][19:0] ad, output logic [$clog2(N+1)-1:0] act);
  typedef enum logic [2:0] {IDLE, REQ, WAIT, NEXT, FIN} s_e; typedef struct packed { s_e s; logic [15:0] c; logic [19:0] a; logic [3:0] t; } cx_t; cx_t [N-1:0] q, d;
  for (genvar i = 0; i < N; i++) begin : g always_comb begin d[i] = q[i]; rq[i] = 0; done[i] = 0; unique case (q[i].s) IDLE: if (st[i]) begin d[i].s = REQ; d[i].c = len[i]; d[i].a = 20'(i) << 10; end REQ: begin rq[i] = 1; if (ack[i]) d[i].s = WAIT; d[i].t = 0; end WAIT: begin d[i].t = q[i].t + 1; if (&q[i].t) d[i].s = NEXT; end NEXT: begin d[i].c = q[i].c - 1; d[i].a = q[i].a + 64; d[i].s = q[i].c <= 1 ? FIN : REQ; end FIN: begin done[i] = 1; d[i].s = IDLE; end default: d[i].s = IDLE; endcase end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) q[i] <= '0; else q[i] <= d[i]; assign ad[i] = q[i].a; end
  always_comb begin act = '0; foreach (q[i]) act += q[i].s != IDLE; end
endmodule
