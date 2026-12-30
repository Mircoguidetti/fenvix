// AXI like interface with ids: reorder buffer, outstanding counters for each id, linked list of free slots, length split at 4 kB
package ax; typedef logic [3:0] id_t; typedef struct packed { id_t id; logic [31:0] addr; logic [7:0] len; logic [2:0] size; logic [1:0] burst; } ax_t; typedef struct packed { id_t id; logic [63:0] data; logic [1:0] resp; logic last; } r_t; endpackage
module g05 import ax::*; #(parameter S = 16) (input logic clk, rst_n, arv, output logic arr, input ax_t ar, output logic mv, input logic mr, output ax_t m, input logic rv, output logic rr, input r_t r, output logic ov, input logic ordy, output r_t o, output logic [15:0] same_id, output logic [4:0] nfree);
  localparam P = $clog2(S); typedef struct packed { logic v, done; id_t id; logic [P-1:0] nxt; logic has; } ent_t;
  ent_t e [S]; logic [63:0] dat [S]; logic [1:0] rs [S]; logic [P-1:0] hd [16], tl [16]; logic [15:0] ne; logic [P-1:0] fr; logic anyf; logic [3:0] rrp; id_t pk; logic pv; logic [12:0] room; logic [15:0] rem; logic act; ax_t cur; logic [15:0] bytes; logic push, pop;
  always_comb begin fr = '0; anyf = 0; nfree = '0; for (int i = S - 1; i >= 0; i--) if (!e[i].v) begin fr = P'(i); anyf = 1; nfree++; end end
  assign room = 13'h1000 - {1'b0, cur.addr[11:0]}, bytes = rem > 16'(room) ? 16'(room) : rem; assign arr = !act, mv = act & anyf, push = mv & mr;
  always_comb begin m = cur; m.len = 8'((bytes + 16'd7) >> 3) - 8'd1; m.id = id_t'(fr); m.size = 3'd3; m.burst = 2'b01; end
  always_comb begin pv = 0; pk = '0; for (int i = 0; i < 16; i++) begin automatic logic [3:0] j = rrp + 4'(i); if (!pv && ne[j] && e[hd[j]].done) begin pv = 1; pk = j; end end end
  assign ov = pv, o = '{id: pk, data: dat[hd[pk]], resp: rs[hd[pk]], last: !e[hd[pk]].has}, pop = ov & ordy, rr = 1, same_id = ne;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin act <= 0; cur <= '0; rem <= 0; ne <= 0; rrp <= 0; for (int i = 0; i < S; i++) e[i] <= '0; for (int i = 0; i < 16; i++) begin hd[i] <= 0; tl[i] <= 0; end end
    else begin
      if (arv & arr) begin act <= 1; cur <= ar; rem <= (16'(ar.len) + 1) << ar.size; end
      if (rv && e[r.id].v) e[r.id].done <= 1;
      if (pop) begin e[hd[pk]].v <= 0; rrp <= pk + 1; if (e[hd[pk]].has) hd[pk] <= e[hd[pk]].nxt; else ne[pk] <= 0; end
      if (push) begin rem <= rem - bytes; cur.addr <= cur.addr + 32'(bytes); if (rem == bytes) act <= 0; e[fr] <= '{v: 1, done: 0, id: cur.id, nxt: 0, has: 0}; tl[cur.id] <= fr; ne[cur.id] <= 1;
        if (ne[cur.id] && !(pop && pk == cur.id && !e[hd[pk]].has)) begin e[tl[cur.id]].nxt <= fr; e[tl[cur.id]].has <= 1; if (pop && pk == cur.id && hd[pk] == tl[cur.id]) hd[pk] <= fr; end else hd[cur.id] <= fr; end
    end
  always_ff @(posedge clk) if (rv) begin dat[r.id] <= r.data; rs[r.id] <= r.resp; end
endmodule
