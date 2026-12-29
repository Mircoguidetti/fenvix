module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [63:0] in0,
  input logic iv1,
  input logic [7:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [7:0] od3,
  output logic ov4,
  output logic [7:0] od4,
  output logic ov5,
  output logic [7:0] od5);
  logic [2:0] pv0; logic [7:0] pd0 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv0 <= 0; else begin if (en0) pv0 <= {pv0[1:0], iv1}; end always @(posedge clk) if (en0) begin pd0[0] <= in1; for (int j=1;j<3;j++) pd0[j] <= pd0[j-1]; end
  wire [7:0] nmq0 = pd0[2];
  logic [7:0] m1 [4];
  logic [1:0] wp1, rp1; logic [2:0] n1; wire full1 = n1 == 4; wire ne1 = n1 != 0; wire pu1 = iv1 & ~full1; wire po1 = en1 & ne1;
  always @(posedge clk) if (~rst_n) wp1 <= 0; else begin if (pu1) wp1 <= wp1 + 1; end
  always @(posedge clk) if (~rst_n) rp1 <= 0; else begin if (po1) rp1 <= rp1 == 3 ? '0 : rp1 + 1'b1; end
  always @(posedge clk) if (~rst_n) n1 <= '0; else begin n1 <= pu1 == po1 ? n1 : pu1 ? n1 + 1'b1 : n1 - 1'b1; end
  always @(posedge clk) if (pu1) m1[wp1] <= in1;
  wire [7:0] nmq1 = m1[rp1];
  typedef enum logic [1:0] {I2, L2, X2, D2} st2_t; st2_t cs2, ns2; logic [7:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; unique case (cs2) I2: if (ne1) ns2 = L2; L2: ns2 = en1 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[7:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always @(posedge clk) if (~rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [7:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= nmq1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  logic [1:0] pv3; logic [7:0] pd3 [2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv3 <= 0; else begin pv3 <= {pv3[0:0], pv0[2]}; end always @(posedge clk) begin pd3[0] <= nmq0; for (int j=1;j<2;j++) pd3[j] <= pd3[j-1]; end
  wire [7:0] nmq3 = pd3[1];
  logic tg4; logic [2:0] sy4; logic [7:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (go2) tg4 <= ~tg4; end always @(posedge clk) if (go2) hd4 <= fd2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  (* ram_style = "block" *) logic [7:0] sm5 [32]; logic [4:0] wa5, ra5; logic [7:0] rq5, r25;
  always @(posedge clk) if (~rst_n) wa5 <= 0; else begin if (pv3[1]) wa5 <= wa5 + 1; end
  assign ra5 = cfg[7:3] ^ wa5;
  always @(posedge clk) if (pv3[1]) sm5[wa5] <= nmq3; always @(posedge clk) if (en0) rq5 <= sm5[ra5];
  always @(posedge clk) r25 <= rq5;
  assign ov0 = pv0[2]; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = ne1; assign od1 = nmq1;
  assign ov2 = go2; assign od2 = fd2;
  assign ov3 = pv3[1]; assign od3 = nmq3;
  assign ov4 = (^sy4[2:1]); always_ff @(posedge clk) od4 <= cq4;
  assign ov5 = ^rq5; always_ff @(posedge clk) od5 <= r25;
endmodule
