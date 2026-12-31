//C k04 clk=2
// interface array with credits and struct type parameter, arbiter over modports by generate, ring stop
interface ch #(parameter type T = logic [7:0], parameter int C = 3)(input logic clk, rst_n); T d; logic v, cr; logic [$clog2(C+1)-1:0] n; wire ok = n != 0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n <= C; else n <= n - $bits(n)'(v) + $bits(n)'(cr);
  task automatic send(input T x); d <= x; v <= 1; endtask modport tx(output d, v, input ok, clk, rst_n, import send); modport rx(input d, v, clk, rst_n, output cr); endinterface
package rg; typedef struct packed { logic [2:0] dst; logic [2:0] src; logic [15:0] p; } f_t; endpackage
module stop import rg::*; #(parameter int ID = 0)(ch.rx i, ch.tx o, input logic iv, input f_t id, output logic ir, output logic ev, output f_t ed);
  f_t q [4]; logic [2:0] w, r; wire ne = w != r; f_t h; assign h = q[r[1:0]]; wire mine = ne && h.dst == ID; wire fwd = ne && !mine && o.ok; assign ir = !(ne && !mine) && o.ok; assign ev = mine; assign ed = h;
  always_ff @(posedge i.clk or negedge i.rst_n) if (!i.rst_n) begin w <= 0; r <= 0; i.cr <= 0; o.v <= 0; end else begin if (i.v) begin q[w[1:0]] <= i.d; w <= w + 1; end i.cr <= mine | fwd; if (mine | fwd) r <= r + 1; o.v <= 0; if (fwd) o.send(h); else if (iv && ir) o.send(id); end
endmodule
module k04 import rg::*; #(parameter N = 4)(input clk, rst_n, input [N-1:0] iv, input f_t id [N], output logic [N-1:0] ir, ev, output f_t ed [N]);
  ch #(f_t, 4) c [N] (clk, rst_n); for (genvar i = 0; i < N; i++) begin : g stop #(i) s(.i(c[i]), .o(c[(i+1) % N]), .iv(iv[i]), .id(id[i]), .ir(ir[i]), .ev(ev[i]), .ed(ed[i])); end
endmodule
