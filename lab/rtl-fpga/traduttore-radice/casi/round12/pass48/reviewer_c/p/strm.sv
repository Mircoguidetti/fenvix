module spill #(parameter type T = logic, parameter bit Bypass = 0) (input logic clk_i, rst_ni, valid_i, output logic ready_o, input T data_i, output logic valid_o, input logic ready_i, output T data_o);
  if (Bypass) begin : b assign valid_o = valid_i, ready_o = ready_i, data_o = data_i; end else begin : s T a_d, b_d; logic a_f, b_f, a_fill, a_drain, b_fill, b_drain;
    always_ff @(posedge clk_i or negedge rst_ni) begin : pa if (!rst_ni) a_d <= T'('0); else if (a_fill) a_d <= data_i; end always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) a_f <= 0; else if (a_fill || a_drain) a_f <= a_fill;
    always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) b_d <= T'('0); else if (b_fill) b_d <= a_d; always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) b_f <= 0; else if (b_fill || b_drain) b_f <= b_fill;
    assign a_fill = valid_i && ready_o, a_drain = (a_f && !b_f), b_fill = a_drain && (!ready_i), b_drain = (b_f && ready_i), ready_o = !a_f || !b_f, valid_o = a_f | b_f, data_o = b_f ? b_d : a_d; end
endmodule
module fork_ #(parameter N = 3) (input logic clk_i, rst_ni, valid_i, output logic ready_o, output logic [N-1:0] valid_o, input logic [N-1:0] ready_i);
  typedef enum logic {READY, WAIT} st_e; logic [N-1:0] on, all; assign ready_o = &on;
  for (genvar i = 0; i < N; i++) begin : g st_e q, d; always_comb begin d = q; valid_o[i] = 0; on[i] = 0; case (q) READY: if (valid_i) begin valid_o[i] = 1; if (ready_i[i]) begin on[i] = 1; if (!ready_o) d = WAIT; end end WAIT: begin on[i] = 1; if (valid_i && ready_o) d = READY; end default: d = READY; endcase end always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) q <= READY; else q <= d; end
endmodule
module t (input logic clk, rst_n, v, output logic r, input logic [47:0] d, output logic [2:0] ov, input logic [2:0] ordy, output logic [2:0][47:0] o, output logic [3:0] tab);
  typedef struct packed { logic [15:0] a; union packed { logic [31:0] w; struct packed { logic signed [15:0] hi, lo; } p; logic [3:0][7:0] b; } u; } x_t; x_t s, m; logic sv, sr; logic [2:0] fv, fr;
  spill #(.T(x_t)) a (.clk_i(clk), .rst_ni(rst_n), .valid_i(v), .ready_o(r), .data_i(x_t'(d)), .valid_o(sv), .ready_i(sr), .data_o(s)); fork_ f (.clk_i(clk), .rst_ni(rst_n), .valid_i(sv), .ready_o(sr), .valid_o(fv), .ready_i(fr));
  always_comb begin m = s; m.u.p.hi = s.u.p.lo >>> s.a[2:0]; m.u.b[0] ^= s.u.b[3]; end
  for (genvar i = 0; i < 3; i++) begin : g x_t q; spill #(.T(x_t), .Bypass(i == 1)) b (.clk_i(clk), .rst_ni(rst_n), .valid_i(fv[i]), .ready_o(fr[i]), .data_i(i == 2 ? m : s), .valid_o(ov[i]), .ready_i(ordy[i]), .data_o(q)); assign o[i] = q; end
  typedef struct packed { logic [3:0] id; logic [15:0] lo, hi; } rule_t; localparam rule_t [3:0] MAP = '{'{id: 4'd3, lo: 16'h1000, hi: 16'h2000}, '{id: 4'd2, lo: 16'h2000, hi: 16'h8000}, '{id: 4'd9, lo: 16'h8000, hi: 16'h0}, '{id: 4'd1, lo: 16'h0, hi: 16'h800}};
  always_comb begin tab = '1; for (int unsigned i = 0; i < 4; i++) if (d[15:0] >= MAP[i].lo && (d[15:0] < MAP[i].hi || MAP[i].hi == '0)) tab = MAP[i].id; end
endmodule
