//C l04 clk=2
// pipeline with elastic buffers via generate chain of modules with parameter types and arrays of structs; valid/ready combinational loop-free; stall broadcast; hazard
module eb #(parameter type T = logic)(input logic clk, rst_n, input logic iv, output logic ir, input T i, output logic ov, input logic or_, output T o); T b; logic bv; assign ir = ~bv; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin bv <= 0; ov <= 0; end else begin if (ir) begin if (~ov | or_) begin ov <= iv; end else bv <= iv; end else if (or_) bv <= 0; end always_ff @(posedge clk) begin if (ir & (~ov | or_)) o <= i; else if (or_) o <= b; if (ir) b <= i; end endmodule
module l04 #(parameter S = 5, N = 3)(input logic clk, rst_n, input logic iv, output logic ir, input logic signed [N-1:0][15:0] a, output logic ov, input logic or_, output logic signed [N-1:0][15:0] y, output logic [$clog2(S+1)-1:0] occ);
  typedef struct packed { logic signed [N-1:0][15:0] d; logic [3:0] t; } p_t; p_t [S:0] p, r; logic [S:0] v, k; assign p[0] = '{d: a, t: '0}, v[0] = iv, ir = k[0], k[S] = or_, ov = v[S], y = p[S].d;
  for (genvar s = 0; s < S; s++) begin : g always_comb begin r[s] = p[s]; r[s].t = p[s].t + 1; for (int i = 0; i < N; i++) r[s].d[i] = (s % 2) ? $signed(p[s].d[i]) >>> 1 : p[s].d[i] + p[s].d[(i+1) % N]; end eb #(p_t) e(.clk, .rst_n, .iv(v[s]), .ir(k[s]), .i(r[s]), .ov(v[s+1]), .or_(k[s+1]), .o(p[s+1])); end
  always_comb begin occ = '0; for (int i = 1; i <= S; i++) occ += v[i]; end
endmodule
