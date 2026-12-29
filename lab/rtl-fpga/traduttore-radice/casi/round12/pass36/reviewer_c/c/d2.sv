// interface based stream crossbar
interface axis_if #(parameter int DW = 32, UW = 2)(input logic clk, input logic rst_n);
  typedef logic [DW-1:0] d_t; d_t tdata; logic [DW/8-1:0] tkeep; logic tlast; logic [UW-1:0] tdest; logic tvalid, tready;
  modport src(output tdata, tkeep, tlast, tdest, tvalid, input tready, clk, rst_n, import fire);
  modport dst(input tdata, tkeep, tlast, tdest, tvalid, clk, rst_n, output tready, import fire);
  function automatic logic fire(); return tvalid & tready; endfunction
endinterface
module axis_reg(axis_if.dst s, axis_if.src m);
  always_ff @(posedge s.clk or negedge s.rst_n)
    if (!s.rst_n) begin m.tvalid <= 1'b0; {m.tdata, m.tkeep, m.tlast, m.tdest} <= '0; end
    else if (s.tready) begin m.tvalid <= s.tvalid; if (s.tvalid) begin m.tdata <= s.tdata; m.tkeep <= s.tkeep; m.tlast <= s.tlast; m.tdest <= s.tdest; end end
  assign s.tready = m.tready | ~m.tvalid;
endmodule
module axis_xbar #(parameter int M = 3, S = 3, DW = 32)(axis_if.dst s [M], axis_if.src m [S]);
  logic [M-1:0][DW-1:0] d; logic [M-1:0][DW/8-1:0] k; logic [M-1:0] l, v; logic [M-1:0][1:0] t; logic [M-1:0][S-1:0] g; logic [S-1:0] rdy;
  for (genvar i = 0; i < M; i++) begin : gm
    assign d[i] = s[i].tdata; assign k[i] = s[i].tkeep; assign l[i] = s[i].tlast; assign v[i] = s[i].tvalid; assign t[i] = s[i].tdest;
    assign s[i].tready = |(g[i] & rdy) || (v[i] && t[i] >= S);
  end
  for (genvar o = 0; o < S; o++) begin : gs
    logic [M-1:0] rq, gt, mask, hold; logic lock; logic [$clog2(M)-1:0] idx;
    for (genvar i = 0; i < M; i++) begin assign rq[i] = v[i] && t[i] == o; assign g[i][o] = gt[i]; end
    wire [M-1:0] mr = rq & mask; wire [M-1:0] a = |mr ? mr : rq; wire [M-1:0] one = a & (~a + 1'b1);
    assign gt = lock ? hold : one;
    always_ff @(posedge s[0].clk or negedge s[0].rst_n) if (!s[0].rst_n) begin mask <= '1; lock <= '0; hold <= '0; end
      else if (m[o].tvalid && m[o].tready) begin hold <= gt; lock <= !m[o].tlast; if (m[o].tlast) mask <= ~((gt - 1'b1) | gt); end
    always_comb begin idx = '0; for (int i = 0; i < M; i++) if (gt[i]) idx |= i[$clog2(M)-1:0]; end
    assign m[o].tdata = d[idx]; assign m[o].tkeep = k[idx]; assign m[o].tlast = l[idx]; assign m[o].tdest = t[idx]; assign m[o].tvalid = |(gt & rq); assign rdy[o] = m[o].tready;
  end
endmodule
module d2 #(parameter int N = 3)(input logic clk, rst_n, input logic [N-1:0] iv, il, input logic [N-1:0][31:0] id, input logic [N-1:0][3:0] ik, input logic [N-1:0][1:0] it, output logic [N-1:0] ir, output logic [N-1:0] ov, ol, output logic [N-1:0][31:0] od, output logic [N-1:0][3:0] ok, input logic [N-1:0] ordy, output logic [7:0] fires);
  axis_if a[N](.*); axis_if b[N](.clk, .rst_n); axis_if c[N](clk, rst_n); axis_if e[N](clk, rst_n); logic [N-1:0] f;
  for (genvar i = 0; i < N; i++) begin : g
    assign a[i].tvalid = iv[i], a[i].tdata = id[i], a[i].tkeep = ik[i], a[i].tlast = il[i], a[i].tdest = it[i], ir[i] = a[i].tready;
    axis_reg r(.s(a[i]), .m(b[i])); axis_reg w(.s(c[i]), .m(e[i]));
    assign ov[i] = e[i].tvalid, od[i] = e[i].tdata, ok[i] = e[i].tkeep, ol[i] = e[i].tlast, e[i].tready = ordy[i]; assign f[i] = e[i].fire();
  end
  axis_xbar #(.M(N), .S(N)) x(.s(b), .m(c));
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) fires <= 0; else fires <= fires + $countones(f);
endmodule
