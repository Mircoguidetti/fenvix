// mixed bench of idioms: sticky status, ring buffers, shift with load, reductions across struct arrays, nested ternaries, inside ranges, wildcard eq, signed compare mixes
package h1; typedef enum logic [2:0] {A0=3'd1, A1=3'd2, A2=3'd4, A3=3'd7} m_e; typedef struct packed {m_e m; logic signed [6:0] v; logic [1:0][3:0] n;} it_t; endpackage
module h01 import h1::*; #(parameter L = 6) (input logic clk, rst_n, input it_t it, input logic push, pop, input logic [2:0] sel, output it_t head, output logic [3:0] cnt, output logic any_neg, output logic signed [9:0] tot, output logic [7:0] fl, output logic [15:0] mix);
  it_t rb [L]; logic [$clog2(L)-1:0] hp, tp; logic [L-1:0] vd; logic [7:0] sticky;
  function automatic logic [$clog2(L)-1:0] nx(input logic [$clog2(L)-1:0] p, input int unsigned k = 1); return ($bits(p)+1)'(p + k) >= L ? p + k - L : p + k; endfunction
  wire full = &vd, empty = ~|vd; 
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin hp <= '0; tp <= '0; vd <= '0; sticky <= 'h0; end else begin
    if (push && (!full || pop)) begin rb[tp] <= it; vd[tp] <= 1'b1; tp <= nx(tp); end
    if (pop && !empty) begin if (!(push && full && tp == hp)) vd[hp] <= 1'b0; hp <= nx(hp); end
    sticky <= (sticky | {full, empty, push & full, pop & empty, it.m inside {A0, [A1:A2]}, it.v < 0, it ==? 18'b1??_????_???1_????_???, it.n[1] > it.n[0]}) & ~{8{sel == 5}}; end
  assign head = empty ? it_t'('0) : rb[hp]; assign fl = sticky; assign cnt = $countones(vd);
  always_comb begin any_neg = '0; tot = '0; foreach (rb[i]) if (vd[i]) begin any_neg |= rb[i].v[6]; tot += rb[i].v; end end
  assign mix = sel == 0 ? {it.v, it.n, 1'b1} : sel < 3 ? {2{it.n}} : it.v * $signed({1'b0, it.n[sel[0]]}) >>> sel[1:0];
endmodule
