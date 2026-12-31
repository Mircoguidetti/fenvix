// interfaces with parameters and types, arrays of interfaces through generate, modport functions, banked memory with conflicts and replies in order
interface mem_if #(parameter int AW = 10, parameter type T = logic [31:0]) (input logic clk, rst_n);
  logic req, we, gnt, rv; logic [AW-1:0] a; T wd, rd; logic [$bits(T)/8-1:0] be;
  function automatic logic fire(); return req & gnt; endfunction
  modport m (output req, we, a, wd, be, input gnt, rv, rd, import fire); modport s (input req, we, a, wd, be, clk, rst_n, output gnt, rv, rd, import fire);
endinterface
module bank #(parameter int AW = 8, parameter type T = logic [31:0]) (mem_if.s p);
  T mem [2**AW]; T q; logic v;
  always_ff @(posedge p.clk) if (p.fire()) begin
    if (p.we) begin for (int i = 0; i < $bits(T) / 8; i++) if (p.be[i]) mem[p.a][8*i +: 8] <= p.wd[8*i +: 8]; end
    q <= mem[p.a];
  end
  always_ff @(posedge p.clk or negedge p.rst_n) if (!p.rst_n) v <= 0; else v <= p.fire() & !p.we;
  assign p.gnt = 1'b1, p.rd = q, p.rv = v;
endmodule
module a06 #(parameter int C = 4, B = 8, AW = 9) (input logic clk, rst_n, input logic [C-1:0] req, we, input logic [C-1:0][AW-1:0] a, input logic [C-1:0][63:0] wd, input logic [C-1:0][7:0] be, output logic [C-1:0] gnt, rv, output logic [C-1:0][63:0] rd);
  typedef struct packed { logic [31:0] hi, lo; } dw_t;
  localparam int BW = $clog2(B);
  mem_if #(.AW(AW - BW), .T(dw_t)) bi [B] (.clk, .rst_n);
  logic [B-1:0][C-1:0] r, g; logic [B-1:0][$clog2(C)-1:0] last; logic [B-1:0] brv; dw_t [B-1:0] brd; logic [C-1:0][BW-1:0] bsel;
  for (genvar b = 0; b < B; b++) begin : gb
    always_comb begin
      for (int c = 0; c < C; c++) r[b][c] = req[c] && a[c][BW-1:0] == BW'(b);
      g[b] = '0;
      for (int k = 1; k <= C; k++) begin automatic int j = (int'(last[b]) + k) % C; if (r[b][j] && g[b] == '0) g[b][j] = 1'b1; end
      {bi[b].req, bi[b].we, bi[b].a, bi[b].wd, bi[b].be} = '0;
      for (int c = 0; c < C; c++) if (g[b][c]) begin bi[b].req = 1; bi[b].we = we[c]; bi[b].a = a[c][AW-1:BW]; bi[b].wd = wd[c]; bi[b].be = be[c]; end
    end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) last[b] <= '0; else for (int c = 0; c < C; c++) if (g[b][c]) last[b] <= $clog2(C)'(c);
    bank #(.AW(AW - BW), .T(dw_t)) m (.p(bi[b])); assign brv[b] = bi[b].rv, brd[b] = bi[b].rd;
  end
  always_comb begin gnt = '0; for (int b = 0; b < B; b++) gnt |= g[b]; end
  always_ff @(posedge clk) for (int c = 0; c < C; c++) begin bsel[c] <= a[c][BW-1:0]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rv <= '0; else rv <= req & gnt & ~we;
  always_comb for (int c = 0; c < C; c++) rd[c] = rv[c] ? brd[bsel[c]] : '0;
endmodule
