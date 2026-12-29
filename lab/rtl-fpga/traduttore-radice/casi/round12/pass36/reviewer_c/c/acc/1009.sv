module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [7:0] in0,
  input logic iv1,
  input logic [71:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [36:0] od0,
  output logic ov1,
  output logic [71:0] od1,
  output logic ov2,
  output logic [71:0] od2,
  output logic ov3,
  output logic [71:0] od3,
  output logic ov4,
  output logic [71:0] od4);
  logic signed [3:0] a0 [3]; logic [3:0] b0 [3]; logic signed [32:0] ac0 [3]; logic signed [36:0] s0;
  for (genvar g=0;g<3;g++) begin : mac0 assign a0[g] = in0[(g*4) % 5 +: 4]; assign b0[g] = cfg[g%8 +: 4]; always @(posedge clk) if (~rst_n) ac0[g] <= '1; else begin if (iv0 & en2) ac0[g] <= cfg[15] ? '0 : ac0[g] - (a0[g] * b0[g]); end end
  always_comb begin s0 = '0; for (int j=0;j<3;j++) s0 += ac0[j]; end
  logic [1:0] pv1; logic [71:0] pd1 [2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv1 <= 0; else begin if (en0) pv1 <= {pv1[0:0], iv1}; end always @(posedge clk) if (en0) begin pd1[0] <= in1; for (int j=1;j<2;j++) pd1[j] <= pd1[j-1]; end
  wire [71:0] nmq1 = pd1[1];
  typedef enum logic [3:0] {I2=1, L2=2, X2=4, D2=8} st2_t; st2_t cs2, ns2; logic [4:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; case (cs2) I2: if (iv1) ns2 = L2; L2: ns2 = en1 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[4:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [71:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= in1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  logic tg3; logic [2:0] sy3; logic [71:0] hd3, cq3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg3 <= 0; else begin if (pv1[1]) tg3 <= ~tg3; end always @(posedge clk) if (pv1[1]) hd3 <= nmq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy3 <= 0; else begin sy3 <= {sy3[1:0], tg3}; end always @(posedge clk) if (^sy3[2:1]) cq3 <= hd3;
  logic tg4; logic [2:0] sy4; logic [71:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (go2) tg4 <= ~tg4; end always @(posedge clk) if (go2) hd4 <= fd2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  assign ov0 = iv0; assign od0 = s0;
  assign ov1 = pv1[1]; always_ff @(posedge clk) od1 <= nmq1;
  assign ov2 = go2; assign od2 = fd2;
  assign ov3 = (^sy3[2:1]); always_ff @(posedge clk) od3 <= cq3;
  assign ov4 = (^sy4[2:1]); always_ff @(posedge clk) od4 <= cq4;
endmodule
