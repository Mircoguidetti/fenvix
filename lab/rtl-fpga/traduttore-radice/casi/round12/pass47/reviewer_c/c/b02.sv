// dual bank scratchpad with byte enables, ECC, registered output and bypass
package ecc; function automatic logic [7:0] enc(input logic [63:0] d); logic [6:0] pos; logic [7:0] c; c = 0; pos = 1;
   for (int i = 0; i < 64; i++) begin pos++; while ((pos & (pos - 1)) == 0) pos++; if (d[i]) c[6:0] ^= pos; end c[7] = ^d ^ ^c[6:0]; return c; endfunction endpackage
module b02 import ecc::*; #(parameter int B = 8, A = 6) (input logic clk, rst, input logic [1:0] req, we, input logic [1:0][A+2:0] ad, input logic [1:0][63:0] wd, input logic [1:0][7:0] be, output logic [1:0] gnt, rv, output logic [1:0][63:0] rd, output logic [1:0] err);
  logic [B-1:0][1:0] hit; logic [B-1:0][71:0] q; logic [B-1:0] cs, bwe; logic [B-1:0][A-1:0] ba; logic [B-1:0][71:0] bd; logic [B-1:0][8:0] bbe; logic pri; logic [1:0][2:0] bk;
  for (genvar b = 0; b < B; b++) begin : g_b
    (* ram_style = "block" *) logic [71:0] m [2**A];
    assign hit[b] = {req[1] && ad[1][2:0] == b, req[0] && ad[0][2:0] == b};
    always_comb begin automatic int w = hit[b][pri] ? int'(pri) : int'(!pri); cs[b] = |hit[b]; bwe[b] = we[w]; ba[b] = ad[w][3+:A]; bd[b] = {enc(wd[w]), wd[w]}; bbe[b] = {&be[w], be[w]}; end
    always_ff @(posedge clk) if (cs[b]) if (bwe[b]) begin for (int i = 0; i < 9; i++) if (bbe[b][i]) m[ba[b]][i*8 +: 8] <= bd[b][i*8 +: 8]; end else q[b] <= m[ba[b]];
  end
  assign gnt[0] = req[0] && !(req[1] && ad[1][2:0] == ad[0][2:0] && pri); assign gnt[1] = req[1] && !(req[0] && ad[1][2:0] == ad[0][2:0] && !pri);
  always_ff @(posedge clk) if (rst) begin pri <= 0; rv <= 0; end else begin rv <= gnt & ~we; for (int i = 0; i < 2; i++) bk[i] <= ad[i][2:0]; if (&req) pri <= !pri; end
  always_comb for (int i = 0; i < 2; i++) begin rd[i] = q[bk[i]][63:0]; err[i] = rv[i] && enc(rd[i]) != q[bk[i]][71:64]; end
endmodule
