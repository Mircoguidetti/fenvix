//C c04 clk=2
// linked-list shared buffer, 8 queues, 32 cells; free list bitmap with find first
module c04 #(parameter Q = 8, C = 32, W = 40)(input clk, rst_n, input push, pop, input [$clog2(Q)-1:0] pq, oq, input [W-1:0] d, output logic full, output logic [Q-1:0] ne, output logic ov, output logic [W-1:0] o, output logic [$clog2(C):0] cnt [Q]);
  localparam CW = $clog2(C); typedef struct packed { logic [CW-1:0] h, t; logic [CW:0] n; } q_t;
  q_t qs [Q]; logic [CW-1:0] nx [C]; logic [W-1:0] m [C]; logic [C-1:0] fr; logic [CW-1:0] f; logic pu, po;
  always_comb begin f = '0; for (int i = C-1; i >= 0; i--) if (fr[i]) f = CW'(i); full = ~|fr; foreach (qs[i]) begin ne[i] = qs[i].n != 0; cnt[i] = qs[i].n; end pu = push & ~full; po = pop & ne[oq]; end
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin fr <= '1; foreach (qs[i]) qs[i] <= '0; ov <= 0; end
    else begin
      ov <= po;
      if (pu) begin fr[f] <= 0; qs[pq].t <= f; if (qs[pq].n == 0 || (po && pq == oq && qs[pq].n == 1)) qs[pq].h <= f; qs[pq].n <= qs[pq].n + 1; end
      if (po) begin fr[qs[oq].h] <= 1; if (!(pu && pq == oq && qs[oq].n == 1)) qs[oq].h <= nx[qs[oq].h]; if (!(pu && pq == oq)) qs[oq].n <= qs[oq].n - 1; else qs[oq].n <= qs[oq].n; end
    end
  always_ff @(posedge clk) begin if (pu) begin m[f] <= d; nx[qs[pq].t] <= f; end if (po) o <= m[qs[oq].h]; end
endmodule
