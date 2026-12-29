module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [39:0] in0,
  input logic iv1,
  input logic [7:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [39:0] od1,
  output logic ov2,
  output logic [39:0] od2,
  output logic ov3,
  output logic [39:0] od3,
  output logic ov4,
  output logic [7:0] od4,
  output logic ov5,
  output logic [7:0] od5);
  logic [3:0] pv0; logic [3:0][7:0] pd0; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv0 <= 0; end else pv0 <= pv0 << 1 | iv1; end always @(posedge clk) pd0 <= {pd0[2:0], 8'(in1)};
  wire [7:0] nmq0 = pd0[3];
  typedef enum logic [2:0] {I1=3, L1=5, X1=0, D1=6} st1_t; st1_t cs1, ns1; logic [7:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; priority case (cs1) I1: if (iv0) ns1 = L1; L1: ns1 = en0 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[7:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always @(posedge clk) if (~rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge clk) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [39:0] fd1; always @(posedge clk) if (cs1 inside {I1, L1}) fd1 <= in0; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  logic [39:0] m2 [8];
  logic [2:0] wp2, rp2; logic [3:0] n2; wire full2 = n2 == 8; wire ne2 = n2 != 0; wire pu2 = go1 & ~full2; wire po2 = en2 & ne2;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp2 <= 0; end else if (pu2) wp2 <= wp2 == 7 ? '0 : wp2 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp2 <= 0; end else if (po2) rp2 <= rp2 + 1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n2 <= '0; end else n2 <= pu2 == po2 ? n2 : pu2 ? n2 + 1'b1 : n2 - 1'b1; end
  always @(posedge clk) if (pu2) m2[wp2] <= fd1;
  wire [39:0] nmq2 = m2[rp2];
  logic [7:0] mk3; wire [7:0] rq3x = nmq0[7:0]; wire [7:0] hi3 = rq3x & mk3; wire [7:0] pk3 = |hi3 ? hi3 : rq3x; logic [7:0] gt3; assign gt3 = pk3 & (~pk3 + 1); always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk3 <= '1; end else if (pv0[3] & |gt3) mk3 <= ~(gt3 | (gt3 - 1)); end
  logic [1:0] pv4; logic [1:0][39:0] pd4; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv4 <= 0; end else pv4 <= pv4 << 1 | ne2; end always @(posedge clk) pd4 <= {pd4[0:0], 40'(nmq2)};
  wire [39:0] nmq4 = pd4[1];
  typedef enum logic [2:0] {I5=3, L5=5, X5=0, D5=6} st5_t; st5_t cs5, ns5; logic [4:0] ct5; logic go5; always_comb begin ns5 = cs5; go5 = 1'b0; unique case (cs5) I5: if (pv4[1]) ns5 = L5; L5: ns5 = en0 ? X5 : L5; X5: begin go5 = 1; if (ct5 == cfg[4:0]) ns5 = D5; end D5: ns5 = I5; default: ns5 = I5; endcase end always @(posedge clk) if (~rst_n) cs5 <= I5; else begin cs5 <= ns5; end always @(posedge clk) if (cs5 == I5) ct5 <= 0; else if (go5) ct5 <= ct5 + 1; logic [39:0] fd5; always @(posedge clk) if (cs5 inside {I5, L5}) fd5 <= nmq4; else if (go5) fd5 <= {fd5[0], fd5} >> 1;
  (* ram_style = "block" *) logic [39:0] sm6 [0:15]; logic [3:0] wa6, ra6; logic [39:0] rq6, r26;
  always @(posedge clk) if (~rst_n) wa6 <= 0; else begin if (pv4[1]) wa6 <= wa6 + 1; end
  assign ra6 = cfg[6:3];
  always @(posedge clk) begin if (pv4[1]) sm6[wa6] = nmq4; rq6 <= sm6[ra6]; end
  always @(posedge clk) r26 <= rq6;
  logic [7:0] mk7; wire [7:0] rq7x = r26[7:0]; wire [7:0] hi7 = rq7x & mk7; wire [7:0] pk7 = |hi7 ? hi7 : rq7x; logic [7:0] gt7; always_comb begin gt7 = '0; for (int j=7;j>=0;j--) if (pk7[j]) gt7 = 8'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk7 <= '1; end else if (pv4[1] & |gt7) mk7 <= ~(gt7 | (gt7 - 1)); end
  assign ov0 = pv0[3]; assign od0 = nmq0;
  assign ov1 = pv4[1]; assign od1 = nmq4;
  assign ov2 = go5; assign od2 = fd5;
  assign ov3 = pv4[1]; assign od3 = r26;
  assign ov4 = (|gt7); always_ff @(posedge clk) od4 <= gt7;
  assign ov5 = (|gt7); assign od5 = gt7;
endmodule
