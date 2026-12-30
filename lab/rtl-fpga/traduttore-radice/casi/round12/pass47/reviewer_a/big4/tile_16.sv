package p; localparam W = 8, A = 24; typedef enum logic [1:0] {IDLE, LOAD, RUN, DRAIN} st_e; typedef struct packed {st_e s; logic [5:0] row; logic last;} ctl_t; typedef struct packed {logic v; logic signed [W-1:0] a; ctl_t c;} ew_t; endpackage
interface col_if; import p::*; logic v; logic signed [A-1:0] s; modport o(output v, s); modport i(input v, s); endinterface
module mac import p::*; #(parameter LAT = 2) (input clk, rst_n, input ew_t w, output ew_t e, col_if.i n, col_if.o s, input logic signed [W-1:0] wt, input wen); logic signed [W-1:0] wr [2]; logic b; logic signed [2*W-1:0] m [LAT]; logic [LAT-1:0] mv;
always_ff @(posedge clk) begin if (wen) begin wr[!b] <= wt; end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin b <= 0; e <= '0; mv <= 0; s.v <= 0; s.s <= '0; end else begin e <= w; if (w.c.s == DRAIN && w.c.last) b <= !b; mv <= {mv[LAT-2:0], w.v}; s.v <= mv[LAT-1]; s.s <= mv[LAT-1] ? n.s + A'(m[LAT-1]) : n.s; end
always_ff @(posedge clk) begin m[0] <= w.a * wr[b]; for (int i = 1; i < LAT; i++) m[i] <= m[i-1]; end endmodule
module t import p::*; (input clk, rst_n, input ew_t [15:0] w, input [15:0][7:0] wt, input [15:0] wen, output logic [15:0][23:0] o, output logic [15:0] ov, output logic signed [7:0] mx);
col_if c [16*(16+1)](); ew_t h [16][16+1];
for (genvar r = 0; r < 16; r++) begin : R assign h[r][0] = w[r]; for (genvar q = 0; q < 16; q++) begin : C mac #(.LAT(2 + (q & 1))) u(.clk, .rst_n, .w(h[r][q]), .e(h[r][q+1]), .n(c[r*16+q]), .s(c[(r+1)*16+q]), .wt(wt[q]), .wen(wen[r])); end end
for (genvar q = 0; q < 16; q++) begin : E assign c[q].v = 0, c[q].s = '0, o[q] = c[16*16+q].s, ov[q] = c[16*16+q].v; end
logic signed [7:0] z [16]; always_comb begin mx = -128; foreach (z[i]) begin z[i] = $signed(o[i]) > 127 ? 127 : $signed(o[i]) < -128 ? -128 : o[i][7:0]; if (ov[i] && z[i] > mx) mx = z[i]; end end
endmodule
