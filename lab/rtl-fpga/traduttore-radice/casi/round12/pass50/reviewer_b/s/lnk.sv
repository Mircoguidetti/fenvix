// shared buffer with linked lists: N queues, two enqueues and two dequeues, free list
module lnk #(parameter Q=SIZE, D=64, A=6)(input logic clk, rst_n, input logic [1:0] ev, input logic [1:0][$clog2(Q)-1:0] eq, dq, input logic [1:0][31:0] ed, input logic [1:0] dv, output logic [1:0][31:0] od, output logic [1:0] ov, output logic full);
  logic [A-1:0] h [Q], t [Q], nx [D], hn [Q], tn [Q]; logic [A:0] c [Q], cn [Q]; logic [31:0] m [D]; logic [D-1:0] fr, fn; logic [1:0][A-1:0] al; logic [1:0] av; logic [1:0] ln; logic [1:0][A-1:0] la;
  always_comb begin hn = h; tn = t; cn = c; fn = fr; od = '0; ov = '0; al = '0; av = '0; ln = '0; la = '0;
    for (int i = 0; i < 2; i++) if (dv[i] && cn[dq[i]] != 0) begin od[i] = m[hn[dq[i]]]; ov[i] = 1; fn[hn[dq[i]]] = 1; hn[dq[i]] = nx[hn[dq[i]]]; cn[dq[i]]--; end
    for (int i = 0; i < 2; i++) if (ev[i]) begin for (int k = 0; k < D; k++) if (fn[k] && fr[k]) begin al[i] = k; av[i] = 1; break; end if (av[i]) begin fn[al[i]] = 0; if (cn[eq[i]] == 0) hn[eq[i]] = al[i]; else begin ln[i] = 1; la[i] = tn[eq[i]]; end tn[eq[i]] = al[i]; cn[eq[i]]++; end end end
  assign full = ~|fr;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin fr <= '1; for (int q = 0; q < Q; q++) begin h[q] <= 0; t[q] <= 0; c[q] <= 0; end end else begin fr <= fn; h <= hn; t <= tn; c <= cn; end
  always_ff @(posedge clk) for (int i = 0; i < 2; i++) if (av[i]) begin m[al[i]] <= ed[i]; if (ln[i]) nx[la[i]] <= al[i]; end
endmodule
