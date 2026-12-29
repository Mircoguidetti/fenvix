module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [63:0] in0,
  input logic iv1,
  input logic [15:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3,
  output logic ov4,
  output logic [15:0] od4);
  typedef enum logic [2:0] {I0=3, L0=5, X0=0, D0=6} st0_t; st0_t cs0, ns0; logic [3:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; unique case (cs0) I0: if (iv0) ns0 = L0; L0: ns0 = en1 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[3:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always_ff @(posedge ckb or negedge rst_n) if (!rst_n) cs0 <= I0; else begin cs0 <= ns0; end always @(posedge ckb) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [63:0] fd0; always @(posedge ckb) if (cs0 inside {I0, L0}) fd0 <= in0; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic [4:0] lz1; logic [15:0] nn1; wire [15:0] nx1 = in1[15:0]; always_comb begin lz1 = 16; for (int j=0;j<16;j++) if (nx1[j]) lz1 = 15-j; end assign nn1 = {nx1, nx1} >> (16 - lz1);
  typedef enum logic [1:0] {I2, L2, X2, D2} st2_t; st2_t cs2, ns2; logic [3:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; unique case (cs2) I2: if (iv1) ns2 = L2; L2: ns2 = en0 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[3:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs2 <= I2; end else cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [15:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= nn1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  logic [63:0] gq3; for (genvar g=0;g<4;g++) begin : cg3 logic l; wire gc; always_latch if (!ckb) l = go0 | te; assign gc = ckb & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq3[g*16 +: 16] <= g; else gq3[g*16 +: 16] <= fd0[g*16 +: 16] ; end
  logic tg4; logic [2:0] sy4; logic [15:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (iv1) tg4 <= ~tg4; end always @(posedge clk) if (iv1) hd4 <= nn1; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge ckb) if (^sy4[2:1]) cq4 <= hd4;
  logic [4:0] lz5; logic [15:0] nn5; wire [15:0] nx5 = fd2[15:0]; function automatic logic [4:0] fz5(input logic [15:0] x); fz5 = 16; for (int j=15;j>=0;j--) if (x[j]) return 15 - j; endfunction assign lz5 = fz5(nx5); assign nn5 = {nx5, nx5} >> (16 - lz5);
  logic [15:0] gq6; for (genvar g=0;g<1;g++) begin : cg6 logic l; wire gc; always_latch if (!clk) l = go2 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq6[g*16 +: 16] <= g; else gq6[g*16 +: 16] <= nn5[g*16 +: 16] ; end
  assign ov0 = go0; assign od0 = fd0;
  assign ov1 = iv1; assign od1 = nn1;
  assign ov2 = go2; always_ff @(posedge clk) od2 <= nn5;
  assign ov3 = go2; assign od3 = gq6;
  assign ov4 = go2; assign od4 = gq6;
endmodule
