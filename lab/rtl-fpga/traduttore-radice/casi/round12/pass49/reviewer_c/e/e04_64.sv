//C e04 clk=2
// tensor DMA address generator: D nested dims with strides, 2D unpacked, burst splitter at 4K, outstanding table with reorder
module e04 #(parameter D = 4, T = 64, AW = 40)(input clk, rst_n, input st, input [AW-1:0] base, input [15:0] sz [D], input signed [23:0] str [D], input ar, output logic av, output logic [AW-1:0] aa, output logic [7:0] al, output logic [$clog2(T)-1:0] ai, input rv, input [$clog2(T)-1:0] ri, input rl, input [63:0] rd, output logic ov, output logic [63:0] od, input ordy, output logic done);
  logic [15:0] c [D]; logic signed [AW-1:0] off [D+1]; logic run; logic [T-1:0] us, cp; logic [$clog2(T)-1:0] hd, tl; logic [63:0] buf_ [T][16]; logic [3:0] wp [T], rp; logic [4:0] ln [T]; logic [AW-1:0] a; logic [12:0] left; logic [D-1:0] wrap;
  always_comb begin off[0] = signed'(base); for (int i = 0; i < D; i++) off[i+1] = off[i] + AW'(signed'({1'b0, c[i]}) * str[i]); a = off[D]; left = 13'h1000 - {1'b0, a[11:0]}; av = run & ~us[tl]; aa = a; al = left[12:3] >= 16 ? 8'd15 : 8'(left[12:3] - 1); ai = tl;
    for (int i = 0; i < D; i++) begin wrap[i] = c[i] == sz[i] - 1; if (i > 0) wrap[i] &= wrap[i-1]; end end
  assign ov = cp[hd]; assign od = buf_[hd][rp]; assign done = ~run & ~|us;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin run <= 0; us <= 0; cp <= 0; hd <= 0; tl <= 0; rp <= 0; foreach (c[i]) c[i] <= 0; foreach (wp[i]) begin wp[i] <= 0; ln[i] <= 0; end end else begin
    if (st & done) begin run <= 1; foreach (c[i]) c[i] <= '0; end
    if (av & ar) begin us[tl] <= 1; ln[tl] <= 5'(al) + 1; wp[tl] <= 0; tl <= tl + 1; if (&wrap) run <= 0; for (int i = 0; i < D; i++) if (i == 0 || wrap[i-1]) c[i] <= wrap[i] || c[i] == sz[i] - 1 ? '0 : c[i] + 1; end
    if (rv) begin wp[ri] <= wp[ri] + 1; if (rl) cp[ri] <= 1; end
    if (ov & ordy) begin if (rp == ln[hd] - 1) begin rp <= 0; us[hd] <= 0; cp[hd] <= 0; hd <= hd + 1; end else rp <= rp + 1; end
  end
  always_ff @(posedge clk) if (rv) buf_[ri][wp[ri]] <= rd;
endmodule
