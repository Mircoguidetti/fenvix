module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [71:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [71:0] od0,
  output logic ov1,
  output logic [71:0] od1,
  output logic ov2,
  output logic [71:0] od2);
  logic [3:0] pv0; logic [3:0][71:0] pd0; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv0 <= 0; end else pv0 <= pv0 << 1 | iv0; end always @(posedge clk) pd0 <= {pd0[2:0], 72'(in0)};
  wire [71:0] nmq0 = pd0[3];
  typedef enum logic [2:0] {I1=3, L1=5, X1=0, D1=6} st1_t; st1_t cs1, ns1; logic [4:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; unique case (cs1) I1: if (pv0[3]) ns1 = L1; L1: ns1 = en2 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[4:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge clk) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [71:0] fd1; always @(posedge clk) if (cs1 inside {I1, L1}) fd1 <= nmq0; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  typedef struct packed { logic [4:0] x; logic signed [35:0] y; logic [30:0] z; } t2; t2 [1:0] p2; t2 o2; always_ff @(posedge clk) begin if (iv0) p2 <= {p2[0], t2'(in0)}; o2.x <= p2[1].x + p2[0].y; o2.y <= p2[cfg[0]].y ^ p2[0].x; o2.z <= p2[0].x > p2[1].z ? p2[1].z : -p2[0].y; end
  assign ov0 = pv0[3]; assign od0 = nmq0;
  assign ov1 = iv0; assign od1 = o2;
  assign ov2 = iv0; always_ff @(posedge clk) od2 <= o2;
endmodule
