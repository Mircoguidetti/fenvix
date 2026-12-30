// multi-clock tile: async resets both polarities, register file with latches, gated write clock, ring stop with 2 directions, deadlock counter, multicast mask
module lrf #(parameter int D = 8, W = 16) (input logic clk, rst_n, te, we, input logic [$clog2(D)-1:0] wa, ra0, ra1, input logic [W-1:0] wd, output logic [W-1:0] rd0, rd1);
  logic [D-1:0] g; logic [W-1:0] wq; logic [D-1:0][W-1:0] m; logic [D-1:0] onehot;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wq <= '0; else if (we) wq <= wd;
  always_comb begin onehot = '0; onehot[wa] = we; end
  for (genvar i = 0; i < D; i++) begin : r logic en; always_latch if (!clk) en = onehot[i] | te; assign g[i] = en & clk; always_latch if (!rst_n) m[i] <= '0; else if (g[i]) m[i] <= wq; end
  assign rd0 = m[ra0]; assign rd1 = m[ra1];
endmodule
module stop #(parameter logic [2:0] ID = 0, parameter int N = 5) (input logic clk, rst, input logic iv, input logic [2:0] idst, input logic [15:0] idat, output logic ir, input logic [20:0] cw_i, cc_i, output logic [20:0] cw_o, cc_o, output logic ev, output logic [15:0] ed, output logic [3:0] starve);
  typedef struct packed {logic v; logic [2:0] dst; logic age; logic [15:0] d;} s_t; s_t wi, ci, wo, co; assign wi = cw_i; assign ci = cc_i; logic hw, hc, dirw; logic signed [3:0] df;
  assign hw = wi.v && wi.dst == ID; assign hc = ci.v && ci.dst == ID && !hw; assign df = 4'(signed'({1'b0, idst})) - 4'(signed'({1'b0, ID})); 
  always_comb begin dirw = df > 0 ? df <= N/2 : df < -(N/2); wo = hw ? '0 : wi; co = hc ? '0 : ci; ir = 1'b0;
    if (iv) if (dirw && !wo.v) begin wo = '{1'b1, idst, 1'b0, idat}; ir = 1; end else if (!dirw && !co.v) begin co = '{v: 1'b1, dst: idst, age: 1'b0, d: idat}; ir = 1; end end
  always_ff @(posedge clk or posedge rst) if (rst) begin cw_o <= '0; cc_o <= '0; ev <= 0; ed <= '0; starve <= '0; end else begin cw_o <= wo; cc_o <= co; ev <= hw | hc; ed <= hw ? wi.d : ci.d; starve <= iv && !ir ? starve + 4'(starve != '1) : '0; end
endmodule
module f4 #(parameter int N = 5) (input logic clk, nclk, rst, input logic te, we, input logic [2:0] wa, ra0, ra1, input logic [15:0] wd, output logic [15:0] rd0, rd1, input logic [N-1:0] iv, input logic [N-1:0][2:0] idst, output logic [N-1:0] ir, ev, output logic [N-1:0][15:0] ed, output logic [N-1:0][3:0] st);
  logic [N-1:0][20:0] w, c; lrf u_rf (.clk(nclk), .rst_n(~rst), .te, .we, .wa, .ra0, .ra1, .wd, .rd0, .rd1);
  for (genvar i = 0; i < N; i++) begin : s stop #(.ID(3'(i)), .N(N)) u (.clk, .rst, .iv(iv[i]), .idst(idst[i]), .idat(rd0 ^ 16'(i)), .ir(ir[i]), .cw_i(w[(i+N-1)%N]), .cc_i(c[(i+1)%N]), .cw_o(w[i]), .cc_o(c[i]), .ev(ev[i]), .ed(ed[i]), .starve(st[i])); end
endmodule
