// interface with modports, array of masters, crossbar
interface vr_if #(parameter type T = logic [7:0])(); logic v, r; T d; modport src(output v, d, input r); modport dst(input v, d, output r); endinterface
module d04_skid #(parameter type T = logic [7:0])(input logic clk, rn, vr_if.dst i, vr_if.src o); T sd; logic sv;
  assign i.r = !sv; assign o.v = i.v | sv, o.d = sv ? sd : i.d;
  always_ff @(posedge clk, negedge rn) if (!rn) sv <= 0; else if (o.v && !o.r) begin sv <= 1; if (!sv) sd <= i.d; end else sv <= 0; endmodule
module d04 #(parameter N = SIZE)(input logic clk, rn, input logic [N-1:0] iv, input logic [N-1:0][12:0] id, output logic [N-1:0] ir, output logic [N-1:0] ov, output logic [N-1:0][7:0] od, input logic [N-1:0] ore);
  typedef struct packed { logic [4:0] dst; logic [7:0] d; } f_t; vr_if #(f_t) a [N](), b [N]();
  logic [N-1:0][N-1:0] rq, gt; logic [N-1:0][4:0] ptr; f_t [N-1:0] bd; logic [N-1:0] br;
  for (genvar i = 0; i < N; i++) begin : g assign a[i].v = iv[i], a[i].d = f_t'(id[i]), ir[i] = a[i].r; d04_skid #(f_t) s(.clk, .rn, .i(a[i]), .o(b[i])); assign bd[i] = b[i].d, b[i].r = br[i]; for (genvar o = 0; o < N; o++) assign rq[o][i] = b[i].v && b[i].d.dst == o; end
  always_comb begin gt = '0; br = '0; ov = '0; od = '0; for (int o = 0; o < N; o++) begin for (int k = 0; k < N; k++) begin automatic int s = (ptr[o] + k) % N; if (rq[o][s] && !ov[o]) begin ov[o] = 1; gt[o][s] = 1; od[o] = bd[s].d; br[s] = ore[o]; end end end end
  always_ff @(posedge clk or negedge rn) if (!rn) ptr <= '0; else for (int o = 0; o < N; o++) if (ov[o] & ore[o]) for (int s = 0; s < N; s++) if (gt[o][s]) ptr[o] <= s == N-1 ? 5'd0 : 5'(s + 1);
endmodule
