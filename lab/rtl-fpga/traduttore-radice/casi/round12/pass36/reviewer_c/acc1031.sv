module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [3:0] in0,
  input logic iv1,
  input logic signed [31:0] in1,
  input logic iv2,
  input logic signed [23:0] in2,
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
  output logic [15:0] od3,
  output logic ov4,
  output logic [15:0] od4);
  logic signed [3:0] a0 [8]; logic signed [3:0] b0 [8]; logic signed [11:0] ac0 [8]; logic signed [15:0] s0;
  for (genvar g=0;g<8;g++) begin : mac0 assign a0[g] = in1[(g*4) % 29 +: 4]; assign b0[g] = cfg[g%8 +: 4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac0[g] <= '0; else begin if (iv1 & en2) ac0[g] <= cfg[15] ? '0 : ac0[g] + ($signed(a0[g]) * $signed({1'b0, b0[g]})); end end
  assign s0 = ac0[0] + ac0[1] + ac0[2] + ac0[3] + ac0[4] + ac0[5] + ac0[6] + ac0[7];
  logic [4:0] lz2; logic [15:0] nn2; wire [15:0] nx2 = s0[15:0]; always_comb begin lz2 = '0; for (int j=15;j>=0;j--) begin if (nx2[j]) break; lz2 = lz2 + 1; end end assign nn2 = {nx2, nx2} >> (16 - lz2);
  logic tg3; logic [2:0] sy3; logic [15:0] hd3, cq3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg3 <= 0; else begin if (iv1) tg3 <= ~tg3; end always @(posedge clk) if (iv1) hd3 <= nn2; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy3 <= 0; else begin sy3 <= {sy3[1:0], tg3}; end always @(posedge ckb) if (^sy3[2:1]) cq3 <= hd3;
  typedef enum logic [1:0] {I4, L4, X4, D4} st4_t; st4_t cs4, ns4; logic [4:0] ct4; logic go4; always_comb begin ns4 = cs4; go4 = 1'b0; unique case (cs4) I4: if (iv1) ns4 = L4; L4: ns4 = en1 ? X4 : L4; X4: begin go4 = 1; if (ct4 == cfg[4:0]) ns4 = D4; end D4: ns4 = I4; default: ns4 = I4; endcase end always @(posedge clk) if (~rst_n) cs4 <= I4; else begin cs4 <= ns4; end always @(posedge clk) if (cs4 == I4) ct4 <= 0; else if (go4) ct4 <= ct4 + 1; logic [15:0] fd4; always @(posedge clk) if (cs4 inside {I4, L4}) fd4 <= s0; else if (go4) fd4 <= {fd4[0], fd4} >> 1;
  logic tg5; logic [2:0] sy5; logic [15:0] hd5, cq5; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg5 <= 0; else begin if (iv1) tg5 <= ~tg5; end always @(posedge clk) if (iv1) hd5 <= nn2; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy5 <= 0; else begin sy5 <= {sy5[1:0], tg5}; end always @(posedge ckb) if (^sy5[2:1]) cq5 <= hd5;
  assign ov0 = iv1; assign od0 = s0;
  assign ov1 = iv1; assign od1 = nn2;
  assign ov2 = (^sy3[2:1]); always_ff @(posedge ckb) od2 <= cq3;
  assign ov3 = (^sy5[2:1]); assign od3 = cq5;
  assign ov4 = (^sy5[2:1]); assign od4 = cq5;
endmodule
