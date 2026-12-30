// cache: 2 way, write back, line of 128 bits, plru, miss fsm with beats, tag cam compare in functions returning structs
module e07 #(parameter SETS = 8) (input logic clk, rst, input logic req, we, input logic [15:0] ad, input logic [31:0] wd, input logic [3:0] be, output logic [31:0] rd, output logic hit, busy, output logic mreq, mwe, output logic [15:0] mad, output logic [31:0] mwd, input logic mack, input logic [31:0] mrd);
  localparam IW = $clog2(SETS), TW = 16 - 4 - IW; typedef struct packed {logic v, d; logic [TW-1:0] t;} tg_t; typedef struct packed {logic hit; logic way;} h_t;
  tg_t [1:0] tags [SETS]; logic [127:0] dat [2][SETS]; logic [SETS-1:0] lru; typedef enum logic [1:0] {RUN, WB, FILL} st_t; st_t st; logic [1:0] bt; logic vw;
  wire [IW-1:0] ix = ad[4 +: IW]; wire [TW-1:0] tg = ad[15 -: TW]; wire [1:0] wo = ad[3:2];
  function automatic h_t look(tg_t [1:0] t, logic [TW-1:0] x); look = '0; for (int w = 0; w < 2; w++) if (t[w].v && t[w].t == x) look = '{hit: 1'b1, way: w[0]}; endfunction
  h_t h; assign h = look(tags[ix], tg); assign hit = req & h.hit & st == RUN, busy = st != RUN, rd = dat[h.way][ix][32*wo +: 32];
  assign mreq = busy, mwe = st == WB, mad = {st == WB ? tags[ix][vw].t : tg, ix, bt, 2'b0}, mwd = dat[vw][ix][32*bt +: 32];
  always_ff @(posedge clk) if (rst) begin foreach (tags[i]) tags[i] <= '0; lru <= '0; st <= RUN; bt <= '0; vw <= 0; end else case (st)
    RUN: if (req) if (h.hit) begin lru[ix] <= ~h.way; if (we) begin tags[ix][h.way].d <= 1; for (int b = 0; b < 4; b++) if (be[b]) dat[h.way][ix][{wo, b[1:0]} * 8 +: 8] <= wd[8*b +: 8]; end end else begin vw <= lru[ix]; bt <= 0; st <= tags[ix][lru[ix]].v && tags[ix][lru[ix]].d ? WB : FILL; end
    WB: if (mack) begin bt <= bt + 1; if (&bt) st <= FILL; end
    FILL: if (mack) begin dat[vw][ix][32*bt +: 32] <= mrd; bt <= bt + 1; if (&bt) begin tags[ix][vw] <= '{1'b1, 1'b0, tg}; st <= RUN; end end default: st <= RUN; endcase
endmodule
