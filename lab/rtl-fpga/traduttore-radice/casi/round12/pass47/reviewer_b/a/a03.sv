// register file 2 write 3 read with bypass, scoreboard, and register windows
module a03 (input logic clk, rst_n, input logic [1:0] we, input logic [1:0][3:0] wa, input logic [1:0][31:0] wd, input logic [2:0][3:0] ra, input logic [1:0] win, input logic issue, input logic [3:0] rd, output logic [2:0][31:0] rq, output logic [2:0] busy);
  logic [31:0] bank [4][8], glob [8]; logic [39:0] sb, sb_n;
  typedef struct packed {logic g; logic [1:0] w; logic [2:0] r;} ix_t;
  function automatic ix_t map(input logic [3:0] a, input logic [1:0] w); map = '{g: ~a[3], w: w, r: a[2:0]}; endfunction
  function automatic logic [5:0] flat(ix_t x); return x.g ? {3'b100, x.r} : {1'b0, x.w, x.r}; endfunction
  always_comb foreach (rq[p]) begin ix_t x; x = map(ra[p], win);
    rq[p] = x.g ? (x.r == 0 ? '0 : glob[x.r]) : bank[x.w][x.r];
    for (int k = 0; k < 2; k++) if (we[k] && wa[k] == ra[p] && ra[p] != 0) rq[p] = wd[k];
    busy[p] = sb[flat(x)] && !(we != 0 && (we[0] && wa[0] == ra[p] || we[1] && wa[1] == ra[p])); end
  always_comb begin sb_n = sb; for (int k = 0; k < 2; k++) if (we[k]) sb_n[flat(map(wa[k], win))] = 1'b0; if (issue && rd != 0) sb_n[flat(map(rd, win))] = 1'b1; end
  always_ff @(posedge clk or negedge rst_n)
    if (~rst_n) begin sb <= '0; glob <= '{default: '0}; bank <= '{default: '{default: '0}}; end
    else begin sb <= sb_n; for (int k = 0; k < 2; k++) if (we[k]) begin automatic ix_t x = map(wa[k], win); if (x.g) begin if (x.r != 0) glob[x.r] <= wd[k]; end else bank[x.w][x.r] <= wd[k]; end end
endmodule
