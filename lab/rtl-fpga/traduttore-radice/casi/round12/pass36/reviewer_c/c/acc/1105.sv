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
  output logic [19:0] od1,
  output logic ov2,
  output logic [23:0] od2);
  logic [3:0] pv0; logic [3:0][23:0] pd0; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv0 <= 0; end else if (en2) pv0 <= pv0 << 1 | iv0; end always @(posedge clk) if (en2) pd0 <= {pd0[2:0], 24'(in0)};
  wire [23:0] nmq0 = pd0[3];
  logic [23:0] m1 [3];
  logic [1:0] wp1, rp1; logic [2:0] n1; wire full1 = n1 == 3; wire ne1 = n1 != 0; wire pu1 = pv0[3] & ~full1; wire po1 = en1 & ne1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp1 <= 0; else begin if (pu1) wp1 <= wp1 == 2 ? '0 : wp1 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp1 <= 0; else begin if (po1) rp1 <= rp1 == 2 ? '0 : rp1 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n1 <= '0; else begin n1 <= n1 + pu1 - po1; end
  always @(posedge clk) if (pu1) m1[wp1] <= nmq0;
  wire [23:0] nmq1 = m1[rp1];
  logic [4:0] a2 [8]; logic [4:0] b2 [8]; logic [15:0] ac2 [8]; logic signed [19:0] s2;
  for (genvar g=0;g<8;g++) begin : mac2 assign a2[g] = nmq1[(g*5) % 20 +: 5]; assign b2[g] = cfg[g%8 +: 5]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac2[g] <= 0; end else ac2[g] <= cfg[15] ? '0 : ac2[g] + (a2[g] * b2[g]); end end
  always_comb begin s2 = '0; for (int j=0;j<8;j++) s2 += ac2[j]; end
  logic tg3; logic [2:0] sy3; logic [23:0] hd3, cq3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg3 <= 0; else begin if (ne1) tg3 <= ~tg3; end always @(posedge clk) if (ne1) hd3 <= nmq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy3 <= 0; else begin sy3 <= {sy3[1:0], tg3}; end always @(posedge clk) if (^sy3[2:1]) cq3 <= hd3;
  assign ov0 = pv0[3]; assign od0 = nmq0;
  assign ov1 = (|s2[1:0]); always_ff @(posedge clk) od1 <= s2;
  assign ov2 = (^sy3[2:1]); assign od2 = cq3;
endmodule
