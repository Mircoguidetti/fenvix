module skid #(parameter type T=logic) (input logic clk, rst_n, input logic iv, output logic ir, input T i, output logic ov, input logic oready, output T o);
  T a, b; logic fa, fb; assign ir = ~fb; assign ov = fa; assign o = a;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {fa,fb} <= 2'b00; else priority if (oready || !fa) begin fa <= fb | iv; fb <= 1'b0; end else if (iv && ir) fb <= 1'b1;
  always_ff @(posedge clk) begin if (oready || !fa) a <= fb ? b : i; if (iv && ir) b <= i; end
endmodule
module pipe #(parameter int S=5) (input logic clk, rst_n, input logic iv, output logic ir, input logic [511:0] d, input logic [3:0] tag, output logic ov, input logic oready, output logic [511:0] q, output logic [3:0] qt);
  typedef struct packed {logic [3:0] tag; logic [15:0][31:0] d;} beat_t; beat_t p [S+1]; logic [S:0] v, r;
  assign p[0] = '{tag, d}; assign v[0]=iv; assign ir=r[0]; assign ov=v[S]; assign r[S]=oready; assign q=p[S].d; assign qt=p[S].tag;
  for (genvar s=0;s<S;s++) begin : g beat_t w; always_comb begin w = p[s]; w.d[s] = p[s].d[s] + p[s].d[15-s]; w.d[p[s].tag] ^= 32'(s); end skid #(beat_t) u(.clk, .rst_n, .iv(v[s]), .ir(r[s]), .i(w), .ov(v[s+1]), .oready(r[s+1]), .o(p[s+1])); end
endmodule
