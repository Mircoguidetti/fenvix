package e_pkg; function automatic logic [7:0] syn(input logic [63:0] d); int c; syn = '0; c = 0; for (int p = 1; c < 64; p++) if ((p & (p-1)) != 0) begin for (int j = 0; j < 7; j++) if (p[j]) syn[j] ^= d[c]; c++; end syn[7] = ^d ^ ^syn[6:0]; endfunction
  function automatic logic [63:0] fix(input logic [63:0] d, input logic [6:0] s); int c = 0; fix = d; for (int p = 1; c < 64; p++) if ((p & (p-1)) != 0) begin if (s == 7'(p)) fix[c] = ~d[c]; c++; end endfunction endpackage
module t import e_pkg::*; #(parameter NB = 16, NP = 16, D = 32, A = $clog2(D*NB)) (input logic clk, rst_n, input logic [NP-1:0] rq, we, input logic [NP-1:0][A-1:0] ad, input logic [NP-1:0][63:0] wd, output logic [NP-1:0] gnt, rv, sbe, dbe, output logic [NP-1:0][63:0] rd, input logic [71:0] flip);
  localparam BW = $clog2(NB); typedef struct packed { logic [7:0] p; logic [63:0] d; } cw_t;
  logic [NB-1:0][NP-1:0] bg; logic [NP-1:0][BW-1:0] bk; cw_t [NB-1:0] bq; logic [$clog2(NP)-1:0] ptr [NB];
  for (genvar b = 0; b < NB; b++) begin : gb (* ram_style = "block" *) cw_t m [D]; logic [A-BW-1:0] a; cw_t w; logic e, c;
    always_comb begin bg[b] = '0; for (int k = 0; k < NP; k++) begin int j; j = (k + int'(ptr[b])) % NP; if (rq[j] && ad[j][BW-1:0] == b && bg[b] == 0) bg[b][j] = 1'b1; end end
    always_comb begin a = '0; w = '0; e = 1'b0; c = |bg[b]; for (int k = 0; k < NP; k++) if (bg[b][k]) begin a |= ad[k][A-1:BW]; w |= cw_t'({syn(wd[k]), wd[k]} ^ flip); e |= we[k]; end end
    always_ff @(posedge clk) if (c) begin if (e) m[a] <= w; else bq[b] <= m[a]; end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) ptr[b] <= '0; else if (c) ptr[b] <= ptr[b] == NP-1 ? '0 : ptr[b] + 1'b1; end
  always_comb begin gnt = '0; for (int b = 0; b < NB; b++) gnt |= bg[b]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv <= '0; bk <= '0; end else begin rv <= gnt & ~we; for (int k = 0; k < NP; k++) bk[k] <= ad[k][BW-1:0]; end
  always_comb for (int k = 0; k < NP; k++) begin automatic cw_t q = bq[bk[k]]; automatic logic [7:0] s = syn(q.d) ^ q.p; rd[k] = fix(q.d, s[6:0]); sbe[k] = rv[k] && ^s; dbe[k] = rv[k] && s != 0 && !(^s); end
endmodule
