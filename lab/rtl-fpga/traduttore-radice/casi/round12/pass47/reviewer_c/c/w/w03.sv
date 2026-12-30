// valid/ready pipeline with combinational ready chain, bubbles collapse, bypass and flush by tag, 12 stages in arrays, counters by function
module w03 #(parameter int S = 12, W = 40) (input logic clk, rst_n, iv, output logic ir, input logic [W-1:0] id, input logic [3:0] itag, output logic ov, input logic orr, output logic [W-1:0] od, input logic fl, input logic [3:0] ft, output logic [4:0] occ);
  typedef struct packed {logic v; logic [3:0] t; logic [W-1:0] d;} p_t; p_t p [S]; logic [S:0] r;
  always_comb begin r[S] = orr; for (int i = S-1; i >= 0; i--) r[i] = !p[i].v || r[i+1]; occ = '0; for (int i = 0; i < S; i++) occ += 5'(p[i].v); end
  function automatic p_t step(input p_t x, input int k, input logic f, input logic [3:0] tg); p_t y; y = x; if (f && x.t == tg) y.v = 0; y.d = k[0] ? {x.d[W-2:0], x.d[W-1]} : x.d + W'(k * 7); return y; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= '{default: '0}; else for (int i = 0; i < S; i++) if (r[i]) p[i] <= step(i == 0 ? p_t'{v: iv, t: itag, d: id} : p[i-1], i, fl, ft); else if (fl && p[i].t == ft) p[i].v <= 0;
  assign ir = r[0]; assign ov = p[S-1].v; assign od = p[S-1].d;
endmodule
