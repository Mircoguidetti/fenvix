module cache #(parameter WAYS = 4, SETS = 16, LINE = 128, AW = 20) (input clk, rst_n, input req, we, input [AW-1:0] addr, input [31:0] wd, input [3:0] be, output logic ack, output logic [31:0] rd, output logic mreq, mwe, output logic [AW-1:0] maddr, output logic [LINE-1:0] mwd, input mack, input [LINE-1:0] mrd, output [31:0] hits);
localparam OB = $clog2(LINE/8), IB = $clog2(SETS), TB = AW - OB - IB, WB = $clog2(WAYS);
typedef struct packed {logic v, d; logic [TB-1:0] t;} tag_t; tag_t tags [SETS][WAYS]; logic [LINE-1:0] data [SETS*WAYS]; logic [WAYS-2:0] plru [SETS];
wire [IB-1:0] ix = addr[OB +: IB]; wire [TB-1:0] tg = addr[AW-1 -: TB]; wire [OB-3:0] wo = addr[OB-1:2]; logic [WAYS-1:0] hv; logic [WB-1:0] hw, vic, w_q; logic hit; typedef enum {LOOK, WBK, FILL} st_t; st_t st; logic [31:0] hc;
for (genvar w = 0; w < WAYS; w++) assign hv[w] = tags[ix][w].v && tags[ix][w].t == tg;
always_comb begin hit = |hv; hw = '0; foreach (hv[w]) if (hv[w]) hw |= WB'(w); end
function automatic logic [WB-1:0] victim(input logic [WAYS-2:0] p); int n; n = 0; victim = '0; for (int l = 0; l < WB; l++) begin victim[WB-1-l] = p[n]; n = 2*n + 1 + int'(p[n]); end endfunction
function automatic logic [WAYS-2:0] touch(input logic [WAYS-2:0] p, input logic [WB-1:0] w); int n; n = 0; touch = p; for (int l = WB-1; l >= 0; l--) begin touch[n] = ~w[l]; n = 2*n + 1 + int'(w[l]); end endfunction
always_comb begin vic = victim(plru[ix]); for (int w = WAYS-1; w >= 0; w--) if (!tags[ix][w].v) vic = w[WB-1:0]; end
wire [LINE-1:0] ln = data[{ix, hw}]; assign rd = ln[32*wo +: 32]; assign ack = st == LOOK && req && hit;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= LOOK; mreq <= 0; mwe <= 0; hc <= 0; w_q <= 0; for (int s = 0; s < SETS; s++) begin plru[s] <= '0; for (int w = 0; w < WAYS; w++) tags[s][w] <= '0; end end
else case (st) LOOK: if (req) if (hit) begin hc <= hc + 1; plru[ix] <= touch(plru[ix], hw); if (we) tags[ix][hw].d <= 1; end else begin w_q <= vic; mreq <= 1; if (tags[ix][vic].v && tags[ix][vic].d) begin st <= WBK; mwe <= 1; maddr <= {tags[ix][vic].t, ix, {OB{1'b0}}}; end else begin st <= FILL; mwe <= 0; maddr <= {tg, ix, OB'(0)}; end end
WBK: if (mack) begin st <= FILL; mwe <= 0; maddr <= {tg, ix, OB'(0)}; end FILL: if (mack) begin st <= LOOK; mreq <= 0; tags[ix][w_q] <= '{v: 1, d: 0, t: tg}; end default: st <= LOOK; endcase
always_ff @(posedge clk) begin if (st == FILL && mack) data[{ix, w_q}] <= mrd; else if (ack && we) for (int b = 0; b < 4; b++) if (be[b]) data[{ix, hw}][32*wo + 8*b +: 8] <= wd[8*b +: 8]; mwd <= data[{ix, vic}]; end assign hits = hc; endmodule
