module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [39:0] in0,
  input logic iv1,
  input logic signed [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [39:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [3:0] od3);
  logic [39:0] m0 [5];
  logic [2:0] wp0, rp0; logic [3:0] n0; wire full0 = n0 == 5; wire ne0 = n0 != 0; wire pu0 = iv0 & ~full0; wire po0 = en1 & ne0;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 == 4 ? '0 : wp0 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 == 4 ? '0 : rp0 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) n0 <= '0; else begin n0 <= pu0 == po0 ? n0 : pu0 ? n0 + 1'b1 : n0 - 1'b1; end
  always @(posedge ckb) if (pu0) m0[wp0] <= in0;
  wire [39:0] nmq0 = m0[rp0];
  wire signed [39:0] x1 = nmq0; logic signed [3:0] y1; wire [2:0] sh1 = cfg[7:3];
  wire signed [39:0] z1 = (x1 >>> sh1) + $signed({1'b0, sh1 != 0 && x1[sh1 - 1]}); always_comb if (z1 > 7) y1 = 7; else if (z1 < -8) y1 = {1'b1, {3{1'b0}}}; else y1 = z1[3:0];
  logic tg2; logic [2:0] sy2; logic [3:0] hd2, cq2; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (ne0) tg2 <= ~tg2; end always @(posedge ckb) if (ne0) hd2 <= y1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  logic [2:0][3:0] m3;
  logic [1:0] wp3, rp3; logic [2:0] n3; wire full3 = n3 == 3; wire ne3 = n3 != 0; wire pu3 = ne0 & ~full3; wire po3 = en1 & ne3;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wp3 <= 0; else begin if (pu3) wp3 <= wp3 == 2 ? '0 : wp3 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) rp3 <= 0; else begin if (po3) rp3 <= rp3 == 2 ? '0 : rp3 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) n3 <= '0; else begin n3 <= n3 + pu3 - po3; end
  always @(posedge ckb) if (pu3) m3[wp3] <= y1;
  wire [3:0] nmq3 = m3[rp3];
  typedef enum logic [2:0] {I4=3, L4=5, X4=0, D4=6} st4_t; st4_t cs4, ns4; logic [3:0] ct4; logic go4; always_comb begin ns4 = cs4; go4 = 1'b0; priority case (cs4) I4: if (ne0) ns4 = L4; L4: ns4 = en2 ? X4 : L4; X4: begin go4 = 1; if (ct4 == cfg[3:0]) ns4 = D4; end D4: ns4 = I4; default: ns4 = I4; endcase end always @(posedge ckb) if (~rst_n) cs4 <= I4; else begin cs4 <= ns4; end always @(posedge ckb) if (cs4 == I4) ct4 <= 0; else if (go4) ct4 <= ct4 + 1; logic [3:0] fd4; always @(posedge ckb) if (cs4 inside {I4, L4}) fd4 <= y1; else if (go4) fd4 <= {fd4[0], fd4} >> 1;
  (* ram_style = "block" *) logic [3:0] sm5 [7:0]; logic [2:0] wa5, ra5; logic [3:0] rq5, r25;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wa5 <= 0; else begin if ((^sy2[2:1])) wa5 <= wa5 + 1; end
  assign ra5 = cfg[5:3] ^ wa5;
  always @(posedge clk) if ((^sy2[2:1])) sm5[wa5] <= cq2; always @(posedge ckb) if (en0) rq5 <= sm5[ra5];
  always @(posedge ckb) r25 <= rq5;
  assign ov0 = ne0; always_ff @(posedge ckb) od0 <= nmq0;
  assign ov1 = ne0; assign od1 = y1;
  assign ov2 = (^sy2[2:1]); always_ff @(posedge clk) od2 <= cq2;
  assign ov3 = ^rq5; always_ff @(posedge ckb) od3 <= r25;
endmodule
