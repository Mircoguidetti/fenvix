// post-processing units of an NPU
package npu;
  typedef enum logic [1:0] {RND_ZERO, RND_HALF_UP, RND_EVEN, RND_FLOOR} rnd_e;
  typedef struct packed { logic valid; logic last; logic [3:0] id; logic signed [31:0] data; } beat_t;
  typedef struct packed { rnd_e rnd; logic [4:0] shift; logic signed [15:0] mult; logic signed [8:0] zp; logic relu; } cfg_t;
  function automatic logic signed [7:0] sat8(input logic signed [33:0] x);
    if (x > 34'sd127) return 8'sd127; else if (x < -34'sd128) return -8'sd128; else return x[7:0];
  endfunction
  function automatic logic signed [47:0] rshift(input logic signed [47:0] x, input logic [4:0] s, input rnd_e m);
    logic signed [47:0] q; logic g, st;
    q = x >>> s; g = s == 0 ? 1'b0 : x[s-1]; st = 0;
    for (int i = 0; i < 48; i++) if (i < int'(s) - 1) st |= x[i];
    unique case (m) RND_ZERO: return q + 48'(x[47] & (g | st)); RND_HALF_UP: return q + 48'(g); RND_EVEN: return q + 48'(g & (st | q[0])); default: return q; endcase
  endfunction
endpackage
module requant import npu::*; #(parameter int L = 4) (input logic clk, rst_n, input cfg_t cfg, input beat_t [L-1:0] in, output logic in_ready, input logic out_ready, output logic out_valid, output logic [L-1:0][7:0] out, output logic [L-1:0] ov);
  logic signed [47:0] p1 [L]; logic v1, v2; logic signed [47:0] p2 [L]; cfg_t c1;
  wire adv = !v2 || out_ready; assign in_ready = adv; assign out_valid = v2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v1 <= 0; v2 <= 0; end else if (adv) begin v1 <= in[0].valid; v2 <= v1; end
  always_ff @(posedge clk) if (adv) begin c1 <= cfg; foreach (p1[i]) begin p1[i] <= in[i].data * cfg.mult; p2[i] <= rshift(p1[i], c1.shift, c1.rnd) + c1.zp; end end
  for (genvar i = 0; i < L; i++) begin : g
    logic signed [33:0] t; assign t = 34'(p2[i]); assign ov[i] = 48'(t) != p2[i];
    assign out[i] = (cfg.relu && t < 0) ? 8'd0 : sat8(t);
  end
endmodule
module top_ai1(input logic clk, rst_n, input logic [31:0] cfg, input logic [3:0][37:0] in, input logic r, output logic rdy, v, output logic [31:0] o, output logic [3:0] ov);
  requant u(.clk, .rst_n, .cfg(npu::cfg_t'(cfg)), .in(in), .in_ready(rdy), .out_ready(r), .out_valid(v), .out(o), .ov(ov));
endmodule
