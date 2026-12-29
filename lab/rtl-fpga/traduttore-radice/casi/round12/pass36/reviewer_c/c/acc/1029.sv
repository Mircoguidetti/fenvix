module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [127:0] in0,
  input logic iv1,
  input logic signed [23:0] in1,
  input logic iv2,
  input logic signed [7:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [23:0] od2);
  logic [3:0] pv0; logic [3:0][23:0] pd0; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin pv0 <= 0; end else if (en1) pv0 <= pv0 << 1 | iv1; end always @(posedge ckb) if (en1) pd0 <= {pd0[2:0], 24'(in1)};
  wire [23:0] nmq0 = pd0[3];
  typedef enum logic [1:0] {I1, L1, X1, D1} st1_t; st1_t cs1, ns1; logic [7:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; unique case (cs1) I1: if (iv1) ns1 = L1; L1: ns1 = en1 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[7:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always_ff @(posedge ckb or negedge rst_n) if (!rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge ckb) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [23:0] fd1; always @(posedge ckb) if (cs1 inside {I1, L1}) fd1 <= in1; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  logic tg2; logic [2:0] sy2; logic [7:0] hd2, cq2; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (iv2) tg2 <= ~tg2; end always @(posedge ckb) if (iv2) hd2 <= in2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  logic [3:0] pv3; logic [3:0][23:0] pd3; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin pv3 <= 0; end else if (en2) pv3 <= pv3 << 1 | pv0[3]; end always @(posedge ckb) if (en2) pd3 <= {pd3[2:0], 24'(nmq0)};
  wire [23:0] nmq3 = pd3[3];
  logic [7:0][23:0] m4;
  logic [2:0] wp4, rp4; logic [3:0] n4; wire full4 = n4 == 8; wire ne4 = n4 != 0; wire pu4 = go1 & ~full4; wire po4 = en0 & ne4;
  always @(posedge ckb) if (~rst_n) wp4 <= 0; else begin if (pu4) wp4 <= wp4 + 1; end
  always @(posedge ckb) if (~rst_n) rp4 <= 0; else begin if (po4) rp4 <= rp4 + 1; end
  always @(posedge ckb) if (~rst_n) n4 <= '0; else begin n4 <= n4 + pu4 - po4; end
  always @(posedge ckb) if (pu4) m4[wp4] <= fd1;
  wire [23:0] nmq4 = m4[rp4];
  assign ov0 = pv0[3]; always_ff @(posedge ckb) od0 <= nmq0;
  assign ov1 = (^sy2[2:1]); always_ff @(posedge clk) od1 <= cq2;
  assign ov2 = ne4; assign od2 = nmq4;
endmodule
