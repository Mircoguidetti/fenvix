// type params, streaming, skid buffer, foreach, output args
module skid #(parameter type T = logic [7:0], parameter bit OPT = 1)(input logic clk, rst_n, input T s_d, input logic s_v, output logic s_r, output T m_d, output logic m_v, input logic m_r);
  T b; logic bv;
  if (OPT) begin : o assign s_r = ~bv; always_ff @(posedge clk or negedge rst_n) if (!rst_n) bv <= 0; else if (s_v && s_r && m_v && !m_r) bv <= 1; else if (m_r) bv <= 0; end
  else begin : n assign s_r = !m_v | m_r; assign bv = 0; end
  always_ff @(posedge clk) if (s_v & s_r) b <= s_d;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin m_v <= 0; m_d <= T'(0); end else if (!m_v || m_r) begin m_v <= s_v | bv; m_d <= bv ? b : s_d; end
endmodule
module t(input logic clk, rst_n, input logic [31:0] d, input logic v, output logic r, output logic [31:0] q, output logic qv, input logic qr, output logic [5:0] ones);
  typedef struct packed {logic [3:0][3:0] n; union packed {logic [15:0] h; logic [1:0][7:0] b;} u;} pkt_t;
  pkt_t p0, p1, p2; logic v1, r1;
  function automatic void swp(input pkt_t a, output pkt_t b, inout logic [5:0] c); b = a; foreach (a.n[i]) begin b.n[i] = a.n[3-i]; c += 6'(a.n[i][0]); end b.u.b = {<<8{a.u.h}}; endfunction
  always_comb begin ones = '0; swp(pkt_t'(d), p0, ones); ones = ones + 6'($countones(p2.u)); end
  skid #(.T(pkt_t)) a(.clk, .rst_n, .s_d(p0), .s_v(v), .s_r(r), .m_d(p1), .m_v(v1), .m_r(r1));
  skid #(.T(pkt_t), .OPT(0)) b(.clk, .rst_n, .s_d(p1), .s_v(v1), .s_r(r1), .m_d(p2), .m_v(qv), .m_r(qr));
  assign q = {<<{p2}};
endmodule
