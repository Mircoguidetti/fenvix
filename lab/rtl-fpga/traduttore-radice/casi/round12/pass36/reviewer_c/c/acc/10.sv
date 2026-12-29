module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [63:0] in0,
  input logic iv1,
  input logic signed [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [63:0] od1,
  output logic ov2,
  output logic [63:0] od2,
  output logic ov3,
  output logic [15:0] od3,
  output logic ov4,
  output logic [15:0] od4,
  output logic ov5,
  output logic [15:0] od5,
  output logic ov6,
  output logic [15:0] od6,
  output logic ov7,
  output logic [15:0] od7);
  logic signed [4:0] a0 [8]; logic [4:0] b0 [8]; logic signed [11:0] ac0 [8]; logic signed [15:0] s0;
  for (genvar g=0;g<8;g++) begin : mac0 assign a0[g] = in0[(g*5) % 60 +: 5]; assign b0[g] = cfg[g%8 +: 5]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac0[g] <= '1; else begin ac0[g] <= cfg[15] ? '0 : ac0[g] - (cfg[4] ? a0[g] * b0[g] : a0[g] - b0[g]); end end
  assign s0 = ac0[0] + ac0[1] + ac0[2] + ac0[3] + ac0[4] + ac0[5] + ac0[6] + ac0[7];
  typedef enum logic [1:0] {I1, L1, X1, D1} st1_t; st1_t cs1, ns1; logic [4:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; priority case (cs1) I1: if (iv1) ns1 = L1; L1: ns1 = en2 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[4:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always @(posedge ckb) if (~rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge ckb) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [63:0] fd1; always @(posedge ckb) if (cs1 inside {I1, L1}) fd1 <= in1; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  typedef enum logic [2:0] {I2=3, L2=5, X2=0, D2=6} st2_t; st2_t cs2, ns2; logic [3:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; case (cs2) I2: if (iv1) ns2 = L2; L2: ns2 = en2 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[3:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always_ff @(posedge ckb or negedge rst_n) if (!rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge ckb) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [63:0] fd2; always @(posedge ckb) if (cs2 inside {I2, L2}) fd2 <= in1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  logic [15:0] gq3; for (genvar g=0;g<4;g++) begin : cg3 logic l; wire gc; always @(*) if (~clk) l = (|s0[1:0]) | te; assign gc = clk & l; always_ff @(posedge gc) gq3[g*4 +: 4] <= s0[g*4 +: 4] ; end
  typedef enum logic [3:0] {I4=1, L4=2, X4=4, D4=8} st4_t; st4_t cs4, ns4; logic [3:0] ct4; logic go4; always_comb begin ns4 = cs4; go4 = 1'b0; case (cs4) I4: if ((|s0[1:0])) ns4 = L4; L4: ns4 = en2 ? X4 : L4; X4: begin go4 = 1; if (ct4 == cfg[3:0]) ns4 = D4; end D4: ns4 = I4; default: ns4 = I4; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs4 <= I4; end else cs4 <= ns4; end always @(posedge clk) if (cs4 == I4) ct4 <= 0; else if (go4) ct4 <= ct4 + 1; logic [15:0] fd4; always @(posedge clk) if (cs4 inside {I4, L4}) fd4 <= gq3; else if (go4) fd4 <= {fd4[0], fd4} >> 1;
  logic [15:0] m5 [3];
  logic [1:0] wp5, rp5; logic [2:0] n5; wire full5 = n5 == 3; wire ne5 = n5 != 0; wire pu5 = go4 & ~full5; wire po5 = en0 & ne5;
  always @(posedge clk) if (~rst_n) wp5 <= 0; else begin if (pu5) wp5 <= wp5 == 2 ? '0 : wp5 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp5 <= 0; else begin if (po5) rp5 <= rp5 == 2 ? '0 : rp5 + 1'b1; end
  always @(posedge clk) if (~rst_n) n5 <= '0; else begin n5 <= n5 + pu5 - po5; end
  always @(posedge clk) if (pu5) m5[wp5] <= fd4;
  wire [15:0] nmq5 = m5[rp5];
  logic [15:0] m6 [5];
  logic [2:0] wp6, rp6; logic [3:0] n6; wire full6 = n6 == 5; wire ne6 = n6 != 0; wire pu6 = (|s0[1:0]) & ~full6; wire po6 = en1 & ne6;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp6 <= 0; end else if (pu6) wp6 <= wp6 == 4 ? '0 : wp6 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp6 <= 0; end else if (po6) rp6 <= rp6 == 4 ? '0 : rp6 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n6 <= '0; end else n6 <= n6 + pu6 - po6; end
  always @(posedge clk) if (pu6) m6[wp6] <= gq3;
  wire [15:0] nmq6 = m6[rp6];
  logic tg7; logic [2:0] sy7; logic [15:0] hd7, cq7; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg7 <= 0; else begin if (go4) tg7 <= ~tg7; end always @(posedge clk) if (go4) hd7 <= fd4; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy7 <= 0; else begin sy7 <= {sy7[1:0], tg7}; end always @(posedge ckb) if (^sy7[2:1]) cq7 <= hd7;
  assign ov0 = (|s0[1:0]); assign od0 = s0;
  assign ov1 = go1; always_ff @(posedge ckb) od1 <= fd1;
  assign ov2 = go2; assign od2 = fd2;
  assign ov3 = (|s0[1:0]); assign od3 = gq3;
  assign ov4 = go4; always_ff @(posedge clk) od4 <= fd4;
  assign ov5 = ne5; assign od5 = nmq5;
  assign ov6 = ne6; assign od6 = nmq6;
  assign ov7 = (^sy7[2:1]); always_ff @(posedge ckb) od7 <= cq7;
endmodule
