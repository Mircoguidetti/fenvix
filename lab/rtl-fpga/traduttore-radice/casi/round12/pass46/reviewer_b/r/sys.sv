package cfg; localparam int R=4, C=4; typedef logic signed [7:0] op_t; typedef logic signed [23:0] acc_t; typedef struct packed {logic v; op_t a;} lane_t;
 function automatic op_t sat(acc_t x, logic [4:0] sh); acc_t r = (x + (acc_t'(1) <<< (sh-1))) >>> sh; if (sh == 0) r = x; return r > 127 ? 8'sd127 : r < -128 ? -8'sd128 : r[7:0]; endfunction endpackage
module pe import cfg::*; (input logic clk, clr, load, input lane_t l, output lane_t r, input acc_t t, output acc_t b); op_t w; acc_t p;
 always_ff @(posedge clk) begin r <= l; if (load) w <= t[7:0]; p <= l.a * w; if (clr) b <= '0; else b <= load ? acc_t'(w) : t + p; end endmodule
module sys import cfg::*; (input clk, clr, load, input lane_t [R-1:0] in, input op_t wt [C], output op_t out [C], input [4:0] sh, output lane_t [0:R-1] tail);
 lane_t h [R][C+1]; acc_t v [R+1][C];
 for (genvar i=0;i<R;i++) begin : gr assign h[i][0] = in[i]; assign tail[i] = h[i][C]; for (genvar j=0;j<C;j++) begin : gc pe u(.l(h[i][j]), .r(h[i][j+1]), .t(v[i][j]), .b(v[i+1][j]), .*); end end
 generate for (genvar j=0;j<C;j++) begin assign v[0][j] = acc_t'(wt[j]); always_ff @(posedge clk) out[j] <= sat(v[R][j], sh); end endgenerate
endmodule
