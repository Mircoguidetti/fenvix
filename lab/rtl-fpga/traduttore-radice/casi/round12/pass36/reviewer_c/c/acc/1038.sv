module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [8:0] in0,
  input logic iv1,
  input logic signed [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [6:0] od1,
  output logic ov2,
  output logic [63:0] od2,
  output logic ov3,
  output logic [63:0] od3,
  output logic ov4,
  output logic [6:0] od4);
  logic [1:0][63:0] m0;
  logic [0:0] wp0, rp0; logic [1:0] n0; wire full0 = n0 == 2; wire ne0 = n0 != 0; wire pu0 = iv1 & ~full0; wire po0 = en2 & ne0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 == 1 ? '0 : wp0 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 == 1 ? '0 : rp0 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n0 <= '0; else begin n0 <= n0 + pu0 - po0; end
  always @(posedge clk) if (pu0) m0[wp0] <= in1;
  wire [63:0] nmq0 = m0[rp0];
  logic [7:0] mk1; wire [7:0] rq1x = nmq0[7:0]; wire [7:0] hi1 = rq1x & mk1; wire [7:0] pk1 = |hi1 ? hi1 : rq1x; logic [7:0] gt1; always_comb begin gt1 = '0; for (int j=7;j>=0;j--) if (pk1[j]) gt1 = 8'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk1 <= '1; end else if (ne0 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  wire signed [63:0] x2 = nmq0; logic signed [6:0] y2; wire [4:0] sh2 = cfg[7:3];
  wire signed [63:0] z2 = (x2 + (sh2 == 0 ? 0 : (64'sd1 <<< (sh2 - 1)))) >>> sh2; always_comb if (z2 > 63) y2 = 63; else if (z2 < -64) y2 = {1'b1, {6{1'b0}}}; else y2 = z2[6:0];
  (* ram_style = "block" *) logic [63:0] sm3 [32]; logic [4:0] wa3, ra3; logic [63:0] rq3, r23;
  always @(posedge clk) if (~rst_n) wa3 <= 0; else begin if (ne0) wa3 <= wa3 + 1; end
  assign ra3 = cfg[7:3] ^ wa3;
  always @(posedge clk) if (ne0) begin if (cfg[0]) sm3[wa3][15:0] <= nmq0[15:0]; if (cfg[1]) sm3[wa3][31:16] <= nmq0[31:16]; if (cfg[2]) sm3[wa3][47:32] <= nmq0[47:32]; if (cfg[3]) sm3[wa3][63:48] <= nmq0[63:48]; end always @(posedge clk) if (en1) rq3 <= sm3[ra3];
  always @(posedge clk) r23 <= rq3;
  typedef enum logic [3:0] {I4=1, L4=2, X4=4, D4=8} st4_t; st4_t cs4, ns4; logic [3:0] ct4; logic go4; always_comb begin ns4 = cs4; go4 = 1'b0; unique case (cs4) I4: if (^rq3) ns4 = L4; L4: ns4 = en0 ? X4 : L4; X4: begin go4 = 1; if (ct4 == cfg[3:0]) ns4 = D4; end D4: ns4 = I4; default: ns4 = I4; endcase end always @(posedge clk) if (~rst_n) cs4 <= I4; else begin cs4 <= ns4; end always @(posedge clk) if (cs4 == I4) ct4 <= 0; else if (go4) ct4 <= ct4 + 1; logic [63:0] fd4; always @(posedge clk) if (cs4 inside {I4, L4}) fd4 <= rq3; else if (go4) fd4 <= {fd4[0], fd4} >> 1;
  logic [2:0] pv5; logic [2:0][6:0] pd5; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv5 <= 0; end else if (en2) pv5 <= pv5 << 1 | ne0; end always @(posedge clk) if (en2) pd5 <= {pd5[1:0], 7'(y2)};
  wire [6:0] nmq5 = pd5[2];
  logic [6:0] m6 [5];
  logic [2:0] wp6, rp6; logic [3:0] n6; wire full6 = n6 == 5; wire ne6 = n6 != 0; wire pu6 = pv5[2] & ~full6; wire po6 = en0 & ne6;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp6 <= 0; else begin if (pu6) wp6 <= wp6 == 4 ? '0 : wp6 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp6 <= 0; else begin if (po6) rp6 <= rp6 == 4 ? '0 : rp6 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n6 <= '0; else begin n6 <= n6 + pu6 - po6; end
  always @(posedge clk) if (pu6) m6[wp6] <= nmq5;
  wire [6:0] nmq6 = m6[rp6];
  assign ov0 = ne0; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = ne0; assign od1 = y2;
  assign ov2 = ^rq3; always_ff @(posedge clk) od2 <= rq3;
  assign ov3 = go4; always_ff @(posedge clk) od3 <= fd4;
  assign ov4 = ne6; always_ff @(posedge clk) od4 <= nmq6;
endmodule
