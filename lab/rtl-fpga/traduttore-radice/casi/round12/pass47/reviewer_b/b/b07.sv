// linked list buffer manager: free list, per queue head/tail, 2 memories with registered read, plus lru
module b07 #(parameter Q = 4, parameter S = 16) (input logic clk, rst_n, enq, deq, input logic [1:0] eq, dq, input logic [31:0] din, output logic [31:0] dout, output logic dv, output logic [Q-1:0] ne, output logic full, output logic [$clog2(S):0] nfree);
  localparam A = $clog2(S); typedef logic [A-1:0] p_t;
  p_t nxt [S], hd [Q], tl [Q], fh, ft; logic [31:0] mem [S]; logic [A:0] len [Q];
  wire do_e = enq && nfree > 1, do_d = deq && ne[dq]; always_comb foreach (len[i]) ne[i] = |len[i]; assign full = nfree <= 1;
  logic ini; p_t ic;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ini <= 1; ic <= 0; fh <= 0; ft <= '1; nfree <= (A+1)'(S); foreach (len[i]) len[i] <= 0; dv <= 0; end
    else if (ini) begin nxt[ic] <= ic + 1'b1; ic <= ic + 1; ini <= ic != S - 1; end
    else begin dv <= do_d; nfree <= nfree - do_e + do_d;
      if (do_e) begin mem[fh] <= din; fh <= nxt[fh]; tl[eq] <= fh; if (ne[eq] && !(do_d && dq == eq && len[eq] == 1)) nxt[tl[eq]] <= fh; else hd[eq] <= fh; end
      if (do_d) begin dout <= mem[hd[dq]]; if (len[dq] != 1) hd[dq] <= nxt[hd[dq]]; nxt[ft] <= hd[dq]; ft <= hd[dq]; end
      for (int i = 0; i < Q; i++) len[i] <= len[i] + (do_e && eq == i) - (do_d && dq == i); end
endmodule
