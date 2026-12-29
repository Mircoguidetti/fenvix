module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [63:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [63:0] od1,
  output logic ov2,
  output logic [63:0] od2);
  logic [3:0] pv0; logic [3:0][63:0] pd0; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin pv0 <= 0; end else if (en1) pv0 <= pv0 << 1 | iv0; end always @(posedge ckb) if (en1) pd0 <= {pd0[2:0], 64'(in0)};
  wire [63:0] nmq0 = pd0[3];
  typedef enum logic [1:0] {I1, L1, X1, D1} st1_t; st1_t cs1, ns1; logic [4:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; priority case (cs1) I1: if (pv0[3]) ns1 = L1; L1: ns1 = en2 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[4:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin cs1 <= I1; end else cs1 <= ns1; end always @(posedge ckb) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [63:0] fd1; always @(posedge ckb) if (cs1 inside {I1, L1}) fd1 <= nmq0; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  typedef struct packed { logic signed [16:0] x; logic [42:0] y; logic [3:0] z; } t2; t2 [1:0] p2; t2 o2; always_ff @(posedge ckb) begin if (iv0) p2 <= {p2[0], t2'(in0)}; o2.x <= p2[1].x + p2[0].y; o2.y <= p2[cfg[0]].y >>> p2[0].x; o2.z <= p2[0].x > p2[1].z ? p2[1].z : -p2[0].y; end
  assign ov0 = pv0[3]; assign od0 = nmq0;
  assign ov1 = iv0; assign od1 = o2;
  assign ov2 = iv0; always_ff @(posedge ckb) od2 <= o2;
endmodule
