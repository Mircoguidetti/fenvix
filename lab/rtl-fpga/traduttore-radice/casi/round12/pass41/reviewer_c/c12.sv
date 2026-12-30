// AXI-ish interface arrays, modports, arbiter, width converter; struct with nested arrays, assignment patterns, foreach, streaming byte swap
interface axs #(parameter DW = 64, UW = 3) (input clk, input rst_n); typedef struct packed {logic [DW-1:0] d; logic [DW/8-1:0] k; logic l; logic [UW-1:0] u;} beat_t; beat_t b; logic v, r; modport m (output b, v, input r, clk, rst_n); modport s (input b, v, clk, rst_n, output r);
 function automatic logic fire(); return v & r; endfunction endinterface
module skid #(parameter DW = 64) (axs.s i, axs.m o);
  localparam BW = $bits(i.b); logic [BW-1:0] sk; logic full;
  assign i.r = ~full;
  always_ff @(posedge i.clk or negedge i.rst_n) if (!i.rst_n) begin full <= 0; o.v <= 0; end else begin
    if (o.r | ~o.v) begin o.v <= i.v | full; o.b <= full ? sk : i.b; full <= 0; end else if (i.v & ~full) begin sk <= i.b; full <= 1; end end
endmodule
module mux_rr #(parameter N = 4) (axs.s i [N], axs.m o);
  logic [N-1:0] v, l; logic [$clog2(N)-1:0] p, g; logic lk; logic [$bits(o.b)-1:0] bs [N];
  for (genvar k = 0; k < N; k++) begin : c assign v[k] = i[k].v; assign bs[k] = i[k].b; assign l[k] = i[k].b.l; assign i[k].r = o.r && g == k; end
  always_comb begin g = p; if (!lk) for (int j = N; j >= 1; j--) if (v[(p + j) % N]) g = $clog2(N)'((p + j) % N); end
  assign o.v = v[g]; assign o.b = bs[g];
  always_ff @(posedge o.clk or negedge o.rst_n) if (!o.rst_n) begin p <= 0; lk <= 0; end else if (o.v && o.r) begin p <= g; lk <= ~l[g]; end
endmodule
module c12 #(parameter N = 4) (input logic clk, rst_n, input logic [N-1:0] iv, output logic [N-1:0] ir, input logic [N-1:0][63:0] id, input logic [N-1:0] il, output logic ov, input logic orr, output logic [31:0] od, output logic [3:0] ok, output logic ol, output logic [63:0] sw);
  axs #(64) a [N] (clk, rst_n); axs #(64) q [N] (clk, rst_n); axs #(64) z (clk, rst_n), y (clk, rst_n);
  for (genvar i = 0; i < N; i++) begin : g assign a[i].v = iv[i], a[i].b = '{d: id[i], k: {8{1'b1}} >> i, l: il[i], u: 3'(i)}, ir[i] = a[i].r; end
  skid sk [N] (.i(a), .o(q)); mux_rr #(N) mx (.i(q), .o(z)); skid s2 (.i(z), .o(y));
  logic h; assign ov = y.v; assign y.r = orr & h; assign {od, ok} = h ? {y.b.d[63:32], y.b.k[7:4]} : {y.b.d[31:0], y.b.k[3:0]}; assign ol = h & y.b.l;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) h <= 0; else if (ov & orr) h <= ~h;
  always_ff @(posedge clk) if (y.fire()) sw <= {<<8{y.b.d}};
endmodule
