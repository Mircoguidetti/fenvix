module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [63:0] in0,
  input logic iv1,
  input logic [71:0] in1,
  input logic iv2,
  input logic signed [39:0] in2,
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
  logic [4:0] lz0; logic [15:0] nn0; wire [15:0] nx0 = in1[15:0]; always_comb begin lz0 = 16; for (int j=0;j<16;j++) if (nx0[j]) lz0 = 15-j; end assign nn0 = {nx0, nx0} >> (16 - lz0);
  logic [4:0] a1 [2]; logic signed [4:0] b1 [2]; logic [11:0] ac1 [2]; logic signed [15:0] s1;
  for (genvar g=0;g<2;g++) begin : mac1 assign a1[g] = nn0[(g*5) % 12 +: 5]; assign b1[g] = cfg[g%8 +: 5]; always @(posedge clk) begin ac1[g] <= cfg[15] ? '0 : ac1[g] - (a1[g] * b1[g]); if (!rst_n) ac1[g] <= '0; end end
  always_comb begin s1 = '0; for (int j=0;j<2;j++) s1 += ac1[j]; end
  logic [1:0] pv2; logic [15:0] pd2 [2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv2 <= 0; else begin if (en0) pv2 <= {pv2[0:0], iv1}; end always @(posedge clk) if (en0) begin pd2[0] <= nn0; for (int j=1;j<2;j++) pd2[j] <= pd2[j-1]; end
  wire [15:0] nmq2 = pd2[1];
  logic [3:0] pv3; logic [15:0] pd3 [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv3 <= 0; else begin pv3 <= {pv3[2:0], iv1}; end always @(posedge clk) begin pd3[0] <= nn0; for (int j=1;j<4;j++) pd3[j] <= pd3[j-1]; end
  wire [15:0] nmq3 = pd3[3];
  logic tg4; logic [2:0] sy4; logic [15:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if ((|s1[1:0])) tg4 <= ~tg4; end always @(posedge clk) if ((|s1[1:0])) hd4 <= s1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  typedef enum logic [1:0] {I6, L6, X6, D6} st6_t; st6_t cs6, ns6; logic [7:0] ct6; logic go6; always_comb begin ns6 = cs6; go6 = 1'b0; priority case (cs6) I6: if ((^sy4[2:1])) ns6 = L6; L6: ns6 = en2 ? X6 : L6; X6: begin go6 = 1; if (ct6 == cfg[7:0]) ns6 = D6; end D6: ns6 = I6; default: ns6 = I6; endcase end always @(posedge clk) if (~rst_n) cs6 <= I6; else begin cs6 <= ns6; end always @(posedge clk) if (cs6 == I6) ct6 <= 0; else if (go6) ct6 <= ct6 + 1; logic [15:0] fd6; always @(posedge clk) if (cs6 inside {I6, L6}) fd6 <= cq4; else if (go6) fd6 <= {fd6[0], fd6} >> 1;
  assign ov0 = iv1; always_ff @(posedge clk) od0 <= nn0;
  assign ov1 = (|s1[1:0]); assign od1 = s1;
  assign ov2 = pv3[3]; assign od2 = nmq3;
  assign ov3 = (^sy4[2:1]); assign od3 = cq4;
  assign ov4 = go6; assign od4 = fd6;
endmodule
