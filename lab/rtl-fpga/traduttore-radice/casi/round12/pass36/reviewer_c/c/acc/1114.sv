module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [63:0] in0,
  input logic iv1,
  input logic signed [15:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3);
  logic [2:0] pv0; logic [2:0][15:0] pd0; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin pv0 <= 0; end else pv0 <= pv0 << 1 | iv1; end always @(posedge ckb) pd0 <= {pd0[1:0], 16'(in1)};
  wire [15:0] nmq0 = pd0[2];
  typedef enum logic [3:0] {I1=1, L1=2, X1=4, D1=8} st1_t; st1_t cs1, ns1; logic [4:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; unique case (cs1) I1: if (iv1) ns1 = L1; L1: ns1 = en1 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[4:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always_ff @(posedge ckb or negedge rst_n) if (!rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge ckb) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [15:0] fd1; always @(posedge ckb) if (cs1 inside {I1, L1}) fd1 <= in1; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  logic [4:0][15:0] m2;
  logic [2:0] wp2, rp2; logic [3:0] n2; wire full2 = n2 == 5; wire ne2 = n2 != 0; wire pu2 = pv0[2] & ~full2; wire po2 = en0 & ne2;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wp2 <= 0; else begin if (pu2) wp2 <= wp2 == 4 ? '0 : wp2 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) rp2 <= 0; else begin if (po2) rp2 <= rp2 == 4 ? '0 : rp2 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) n2 <= '0; else begin n2 <= pu2 == po2 ? n2 : pu2 ? n2 + 1'b1 : n2 - 1'b1; end
  always @(posedge ckb) if (pu2) m2[wp2] <= nmq0;
  wire [15:0] nmq2 = m2[rp2];
  typedef enum logic [2:0] {I3=3, L3=5, X3=0, D3=6} st3_t; st3_t cs3, ns3; logic [3:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; unique case (cs3) I3: if (pv0[2]) ns3 = L3; L3: ns3 = en1 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[3:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always @(posedge ckb) if (~rst_n) cs3 <= I3; else begin cs3 <= ns3; end always @(posedge ckb) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [15:0] fd3; always @(posedge ckb) if (cs3 inside {I3, L3}) fd3 <= nmq0; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  logic [4:0] lz4; logic [15:0] nn4; wire [15:0] nx4 = fd3[15:0]; always_comb begin lz4 = 16; for (int j=0;j<16;j++) if (nx4[j]) lz4 = 15-j; end assign nn4 = {nx4, nx4} >> (16 - lz4);
  assign ov0 = pv0[2]; always_ff @(posedge ckb) od0 <= nmq0;
  assign ov1 = ne2; always_ff @(posedge ckb) od1 <= nmq2;
  assign ov2 = go3; assign od2 = fd3;
  assign ov3 = go3; always_ff @(posedge ckb) od3 <= nn4;
endmodule
