module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [23:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [23:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [23:0] od3,
  output logic ov4,
  output logic [36:0] od4,
  output logic ov5,
  output logic [3:0] od5,
  output logic ov6,
  output logic [3:0] od6);
  logic [3:0] pv0; logic [23:0] pd0 [4]; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) pv0 <= 0; else begin pv0 <= {pv0[2:0], iv0}; end always @(posedge ckb) begin pd0[0] <= in0; for (int j=1;j<4;j++) pd0[j] <= pd0[j-1]; end
  wire [23:0] nmq0 = pd0[3];
  logic [2:0][23:0] m1;
  logic [1:0] wp1, rp1; logic [2:0] n1; wire full1 = n1 == 3; wire ne1 = n1 != 0; wire pu1 = pv0[3] & ~full1; wire po1 = en0 & ne1;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wp1 <= 0; else begin if (pu1) wp1 <= wp1 == 2 ? '0 : wp1 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) rp1 <= 0; else begin if (po1) rp1 <= rp1 == 2 ? '0 : rp1 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) n1 <= '0; else begin n1 <= n1 + pu1 - po1; end
  always @(posedge ckb) if (pu1) m1[wp1] <= nmq0;
  wire [23:0] nmq1 = m1[rp1];
  typedef enum logic [2:0] {I2=3, L2=5, X2=0, D2=6} st2_t; st2_t cs2, ns2; logic [4:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; unique case (cs2) I2: if (ne1) ns2 = L2; L2: ns2 = en2 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[4:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always @(posedge ckb) if (~rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge ckb) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [23:0] fd2; always @(posedge ckb) if (cs2 inside {I2, L2}) fd2 <= nmq1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  logic [2:0] pv3; logic [2:0][23:0] pd3; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin pv3 <= 0; end else pv3 <= pv3 << 1 | ne1; end always @(posedge ckb) pd3 <= {pd3[1:0], 24'(nmq1)};
  wire [23:0] nmq3 = pd3[2];
  wire signed [23:0] x4 = nmq1; logic signed [3:0] y4; wire [3:0] sh4 = cfg[7:3];
  function automatic logic signed [3:0] fs4(input logic signed [23:0] q); if (q > 24'sd7) return 7; if (q < -24'sd8) return -8; return q; endfunction wire signed [23:0] z4 = x4 >>> sh4; always_comb y4 = fs4(z4);
  logic tg5; logic [2:0] sy5; logic [23:0] hd5, cq5; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg5 <= 0; else begin if (pv3[2]) tg5 <= ~tg5; end always @(posedge ckb) if (pv3[2]) hd5 <= nmq3; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy5 <= 0; else begin sy5 <= {sy5[1:0], tg5}; end always @(posedge ckb) if (^sy5[2:1]) cq5 <= hd5;
  logic signed [3:0] a6 [4]; logic [3:0] b6 [4]; logic signed [32:0] ac6 [4]; logic signed [36:0] s6;
  for (genvar g=0;g<4;g++) begin : mac6 assign a6[g] = nmq3[(g*4) % 21 +: 4]; assign b6[g] = cfg[g%8 +: 4]; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin ac6[g] <= 0; end else if (pv3[2]) ac6[g] <= cfg[15] ? '0 : ac6[g] + (cfg[4] ? a6[g] * b6[g] : a6[g] - b6[g]); end end
  assign s6 = ac6[0] + ac6[1] + ac6[2] + ac6[3];
  assign ov0 = pv0[3]; assign od0 = nmq0;
  assign ov1 = go2; assign od1 = fd2;
  assign ov2 = ne1; assign od2 = y4;
  assign ov3 = (^sy5[2:1]); always_ff @(posedge ckb) od3 <= cq5;
  assign ov4 = (|s6[1:0]); assign od4 = s6;
  assign ov5 = ne1; assign od5 = y4;
  assign ov6 = ne1; assign od6 = y4;
endmodule
