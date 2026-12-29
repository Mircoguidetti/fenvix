module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [3:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [3:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [3:0] od3);
  typedef enum logic [3:0] {I1=1, L1=2, X1=4, D1=8} st1_t; st1_t cs1, ns1; logic [3:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; case (cs1) I1: if (iv0) ns1 = L1; L1: ns1 = en2 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[3:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge clk) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [3:0] fd1; always @(posedge clk) if (cs1 inside {I1, L1}) fd1 <= in0; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= in0;
  assign ov1 = go1; always_ff @(posedge clk) od1 <= fd1;
  assign ov2 = go1; always_ff @(posedge clk) od2 <= fd1;
  assign ov3 = go1; assign od3 = fd1;
endmodule
