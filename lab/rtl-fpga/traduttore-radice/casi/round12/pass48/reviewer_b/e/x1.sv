// hierarchical: accumulator buffer w/ two banks as [2][N], requant, gated clk per lane, package fn with ref-free struct outputs
package ap; parameter int N = 4; typedef logic signed [7:0] i8; typedef logic signed [23:0] i24; typedef struct packed {logic last; logic [1:0] op; i8 [N-1:0] d;} beat_t;
 function automatic i8 rq(input i24 x, input logic [4:0] s, input logic rnd); logic signed [24:0] y; y = 25'(x) + (rnd && s != 0 ? 25'sd1 <<< (s-1) : 25'sd0); y = y >>> s; if (y > 127) return 8'sd127; if (y < -128) return -8'sd128; return y[7:0]; endfunction endpackage
module lane import ap::*; (input logic gclk, rst_n, input logic bank, clr, input logic [1:0] a, input i8 d, w, output i24 q0, q1); i24 m[2][4]; always_ff @(posedge gclk or negedge rst_n) if (!rst_n) m <= '{default:'0}; else begin m[bank][a] <= (clr ? 24'sd0 : m[bank][a]) + d*w; end assign q0 = m[0][a], q1 = m[1][a]; endmodule
module t import ap::*; (input logic clk, rst_n, input logic v, input beat_t b, input i8 [N-1:0] w, input logic [1:0] a, input logic [4:0] sh, input logic rnd, output i8 [N-1:0] o, output logic ov);
 logic bank, en_l, vq; beat_t bq; i8 [N-1:0] wq; logic [1:0] aq; wire g = clk & en_l; always_latch if (!clk) en_l = vq; i24 q[2][N];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin {bank,vq,ov} <= '0; bq<='0; wq<='0; aq<='0; end else begin vq<=v; bq<=b; wq<=w; aq<=a; ov <= vq & bq.last; if (vq & bq.last) bank <= ~bank; end
 for (genvar i=0;i<N;i++) begin : l lane u(.gclk(g), .rst_n, .bank, .clr(bq.op==1), .a(aq), .d(bq.d[i]), .w(wq[i]), .q0(q[0][i]), .q1(q[1][i])); always_ff @(posedge clk) o[i] <= rq(q[~bank][i], sh, rnd); end
endmodule
