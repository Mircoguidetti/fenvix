module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [31:0] in0,
  input logic iv1,
  input logic [3:0] in1,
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
  output logic [2:0] od4);
  logic [1:0] pv0; logic [1:0][3:0] pd0; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv0 <= 0; end else if (en2) pv0 <= pv0 << 1 | iv1; end always @(posedge clk) if (en2) pd0 <= {pd0[0:0], 4'(in1)};
  wire [3:0] nmq0 = pd0[1];
  logic [2:0] mk1; wire [2:0] rq1x = in0[2:0]; wire [2:0] hi1 = rq1x & mk1; wire [2:0] pk1 = |hi1 ? hi1 : rq1x; logic [2:0] gt1; assign gt1 = pk1 & -pk1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk1 <= '1; else begin if (iv0 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  logic [2:0] lz2; logic [3:0] nn2; wire [3:0] nx2 = in1[3:0]; always_comb begin lz2 = 4; for (int j=0;j<4;j++) if (nx2[j]) lz2 = 3-j; end assign nn2 = nx2 << lz2;
  logic tg3; logic [2:0] sy3; logic [3:0] hd3, cq3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg3 <= 0; else begin if (pv0[1]) tg3 <= ~tg3; end always @(posedge clk) if (pv0[1]) hd3 <= nmq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy3 <= 0; else begin sy3 <= {sy3[1:0], tg3}; end always @(posedge clk) if (^sy3[2:1]) cq3 <= hd3;
  typedef enum logic [2:0] {I4=3, L4=5, X4=0, D4=6} st4_t; st4_t cs4, ns4; logic [4:0] ct4; logic go4; always_comb begin ns4 = cs4; go4 = 1'b0; case (cs4) I4: if ((|gt1)) ns4 = L4; L4: ns4 = en1 ? X4 : L4; X4: begin go4 = 1; if (ct4 == cfg[4:0]) ns4 = D4; end D4: ns4 = I4; default: ns4 = I4; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs4 <= I4; else begin cs4 <= ns4; end always @(posedge clk) if (cs4 == I4) ct4 <= 0; else if (go4) ct4 <= ct4 + 1; logic [2:0] fd4; always @(posedge clk) if (cs4 inside {I4, L4}) fd4 <= gt1; else if (go4) fd4 <= {fd4[0], fd4} >> 1;
  logic [2:0] pv6; logic [2:0][2:0] pd6; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv6 <= 0; end else if (en2) pv6 <= pv6 << 1 | go4; end always @(posedge clk) if (en2) pd6 <= {pd6[1:0], 3'(fd4)};
  wire [2:0] nmq6 = pd6[2];
  assign ov0 = pv0[1]; assign od0 = nmq0;
  assign ov1 = iv1; assign od1 = nn2;
  assign ov2 = go4; assign od2 = fd4;
  assign ov3 = (^sy3[2:1]); assign od3 = cq3;
  assign ov4 = pv6[2]; assign od4 = nmq6;
endmodule
