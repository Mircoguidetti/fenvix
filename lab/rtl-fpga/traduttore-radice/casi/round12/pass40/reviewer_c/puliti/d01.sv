// array of interfaces between tiles, class parameter functions, type parameters, packed unions, skid buffers
interface vr_if #(parameter type T = logic [7:0]) (); T d; logic v, r; modport src (output d, v, input r); modport dst (input d, v, output r, import hs); function automatic logic hs(); return v & r; endfunction endinterface
package tp; typedef union packed { logic [31:0] w; logic [1:0][15:0] h; logic [3:0][7:0] b; } lane_t; typedef struct packed { lane_t [1:0] l; logic [1:0] mode; logic last; } beat_t;
 virtual class U #(parameter int W=8); static function logic [W-1:0] sat(input logic signed [W+3:0] x); if (x > $signed({5'b0,{(W-1){1'b1}}})) return {1'b0,{(W-1){1'b1}}}; else if (x < -(1<<(W-1))) return {1'b1,{(W-1){1'b0}}}; else return x[W-1:0]; endfunction endclass endpackage
module skid import tp::*; #(parameter type T = beat_t) (input logic clk, rst_n, vr_if.dst i, vr_if.src o);
  T b; logic bv; assign i.r = ~bv; assign o.v = i.v | bv; assign o.d = bv ? b : i.d;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) bv <= 1'b0; else if (i.v && i.r && !o.r) begin bv <= 1'b1; b <= i.d; end else if (o.r) bv <= 1'b0;
endmodule
module tile import tp::*; #(parameter int ID=0) (input logic clk, rst_n, input logic [7:0] cfg, vr_if.dst i, vr_if.src o);
  beat_t q, n; logic v;
  always_comb begin n = i.d;
    unique case (i.d.mode) 2'd0: foreach (n.l[k]) for (int b=0;b<4;b++) n.l[k].b[b] = U#(8)::sat(12'(signed'(i.d.l[k].b[b])) + 12'(signed'(cfg)) + 12'(ID));
      2'd1: foreach (n.l[k]) for (int h=0;h<2;h++) n.l[k].h[h] = U#(16)::sat(20'(signed'(i.d.l[k].h[h])) * 20'sd3 - 20'(signed'(cfg)));
      2'd2: for (int k=0;k<2;k++) begin automatic logic [31:0] t; t = {<<8{i.d.l[1-k].w}}; n.l[k].w = t ^ {4{cfg}}; end default: n.l = {i.d.l[0], i.d.l[1]}; endcase end
  assign i.r = !v || o.r; assign o.v = v; assign o.d = q;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v <= 0; q <= '0; end else if (i.r) begin v <= i.v; if (i.hs()) q <= n; end
endmodule
module d01 import tp::*; #(parameter int N=3) (input logic clk, rst_n, input beat_t d, input logic v, output logic r, output beat_t q, output logic qv, input logic qr, input logic [N-1:0][7:0] cfg);
  vr_if #(beat_t) a [N+1] (); vr_if #(beat_t) m [N] ();
  assign a[0].d = d; assign a[0].v = v; assign r = a[0].r; assign q = a[N].d; assign qv = a[N].v; assign a[N].r = qr;
  for (genvar i=0;i<N;i++) begin : g tile #(.ID(i*5)) t (.clk, .rst_n, .cfg(cfg[i]), .i(a[i]), .o(m[i])); skid s (.clk, .rst_n, .i(m[i]), .o(a[i+1])); end
endmodule
