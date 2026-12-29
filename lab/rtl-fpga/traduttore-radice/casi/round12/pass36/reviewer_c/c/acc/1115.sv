module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [3:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [3:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [2:0] od2,
  output logic ov3,
  output logic [3:0] od3,
  output logic ov4,
  output logic [3:0] od4,
  output logic ov5,
  output logic [3:0] od5,
  output logic ov6,
  output logic [3:0] od6,
  output logic ov7,
  output logic [3:0] od7);
  logic [2:0] mk2; wire [2:0] rq2x = in0[2:0]; wire [2:0] hi2 = rq2x & mk2; wire [2:0] pk2 = |hi2 ? hi2 : rq2x; logic [2:0] gt2; always_comb begin gt2 = '0; for (int j=2;j>=0;j--) if (pk2[j]) gt2 = 3'(1) << j; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk2 <= '1; else begin if (iv0 & |gt2) mk2 <= ~(gt2 | (gt2 - 1)); end
  logic tg4; logic [2:0] sy4; logic [3:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (iv0) tg4 <= ~tg4; end always @(posedge clk) if (iv0) hd4 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  logic [3:0] m5 [3];
  logic [1:0] wp5, rp5; logic [2:0] n5; wire full5 = n5 == 3; wire ne5 = n5 != 0; wire pu5 = iv0 & ~full5; wire po5 = en1 & ne5;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp5 <= 0; else begin if (pu5) wp5 <= wp5 == 2 ? '0 : wp5 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp5 <= 0; else begin if (po5) rp5 <= rp5 == 2 ? '0 : rp5 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n5 <= '0; else begin n5 <= pu5 == po5 ? n5 : pu5 ? n5 + 1'b1 : n5 - 1'b1; end
  always @(posedge clk) if (pu5) m5[wp5] <= in0;
  wire [3:0] nmq5 = m5[rp5];
  typedef enum logic [1:0] {I6, L6, X6, D6} st6_t; st6_t cs6, ns6; logic [4:0] ct6; logic go6; always_comb begin ns6 = cs6; go6 = 1'b0; case (cs6) I6: if (iv0) ns6 = L6; L6: ns6 = en0 ? X6 : L6; X6: begin go6 = 1; if (ct6 == cfg[4:0]) ns6 = D6; end D6: ns6 = I6; default: ns6 = I6; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs6 <= I6; else begin cs6 <= ns6; end always @(posedge clk) if (cs6 == I6) ct6 <= 0; else if (go6) ct6 <= ct6 + 1; logic [3:0] fd6; always @(posedge clk) if (cs6 inside {I6, L6}) fd6 <= in0; else if (go6) fd6 <= {fd6[0], fd6} >> 1;
  typedef enum logic [3:0] {I7=1, L7=2, X7=4, D7=8} st7_t; st7_t cs7, ns7; logic [3:0] ct7; logic go7; always_comb begin ns7 = cs7; go7 = 1'b0; unique case (cs7) I7: if (ne5) ns7 = L7; L7: ns7 = en1 ? X7 : L7; X7: begin go7 = 1; if (ct7 == cfg[3:0]) ns7 = D7; end D7: ns7 = I7; default: ns7 = I7; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs7 <= I7; end else cs7 <= ns7; end always @(posedge clk) if (cs7 == I7) ct7 <= 0; else if (go7) ct7 <= ct7 + 1; logic [3:0] fd7; always @(posedge clk) if (cs7 inside {I7, L7}) fd7 <= nmq5; else if (go7) fd7 <= {fd7[0], fd7} >> 1;
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= in0;
  assign ov1 = iv0; assign od1 = in0;
  assign ov2 = (|gt2); always_ff @(posedge clk) od2 <= gt2;
  assign ov3 = iv0; assign od3 = in0;
  assign ov4 = (^sy4[2:1]); always_ff @(posedge clk) od4 <= cq4;
  assign ov5 = ne5; assign od5 = nmq5;
  assign ov6 = go7; assign od6 = fd7;
  assign ov7 = go7; assign od7 = fd7;
endmodule
