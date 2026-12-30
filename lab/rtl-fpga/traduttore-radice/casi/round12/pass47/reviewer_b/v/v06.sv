// tag cache, 2 way, write back, victim by plru, wide lines with part select
module v06(input logic clk, rst, req, we, input logic [9:0] a, input logic [31:0] wd, input logic [3:0] be, output logic hit, output logic [31:0] rd, output logic mreq, mwe, output logic [9:0] ma, output logic [127:0] mwd, input logic mack, input logic [127:0] mrd);
  localparam S=4; logic [127:0] da [2][S]; logic [3:0] tg [2][S]; logic [S-1:0] vl [2], dt [2]; logic [S-1:0] lru; enum {IDLE, WB, FILL} st;
  wire [1:0] ix = a[5:4]; wire [3:0] t = a[9:6]; logic [1:0] h; logic w; logic v;
  always_comb begin for (int i=0;i<2;i++) h[i] = vl[i][ix] && tg[i][ix] == t; w = h[1]; hit = req && |h && st == IDLE; rd = da[w][ix][a[3:2]*32 +: 32]; v = lru[ix];
    mreq = st != IDLE; mwe = st == WB; ma = {st == WB ? tg[v][ix] : t, ix, 4'b0}; mwd = da[v][ix]; end
  always_ff @(posedge clk) if (rst) begin vl <= '{default:'0}; dt <= '{default:'0}; lru <= '0; st <= IDLE; end else unique case (st)
    IDLE: if (hit) begin lru[ix] <= ~w; if (we) begin dt[w][ix] <= 1; for (int b=0;b<4;b++) if (be[b]) da[w][ix][{a[3:2], 5'(b*8)} +: 8] <= wd[8*b +: 8]; end end else if (req) st <= vl[v][ix] && dt[v][ix] ? WB : FILL;
    WB: if (mack) begin dt[v][ix] <= 0; st <= FILL; end
    FILL: if (mack) begin da[v][ix] <= mrd; tg[v][ix] <= t; vl[v][ix] <= 1; st <= IDLE; end endcase
endmodule
