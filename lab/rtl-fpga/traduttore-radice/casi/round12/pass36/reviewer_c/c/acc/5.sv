module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [31:0] in0,
  input logic iv1,
  input logic [15:0] in1,
  input logic iv2,
  input logic signed [7:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [2:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [2:0] od2,
  output logic ov3,
  output logic [2:0] od3);
  logic [2:0] mk0; wire [2:0] rq0x = in1[2:0]; wire [2:0] hi0 = rq0x & mk0; wire [2:0] pk0 = |hi0 ? hi0 : rq0x; logic [2:0] gt0; assign gt0 = pk0 & (~pk0 + 1); always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk0 <= '1; else begin if (iv1 & |gt0) mk0 <= ~(gt0 | (gt0 - 1)); end
  logic [4:0] lz1; logic [15:0] nn1; wire [15:0] nx1 = in1[15:0]; always_comb begin lz1 = 16; for (int j=0;j<16;j++) if (nx1[j]) lz1 = 15-j; end assign nn1 = nx1 << lz1 >> cfg[1:0];
  logic [7:0] m2 [8];
  logic [2:0] wp2, rp2; logic [3:0] n2; wire full2 = n2 == 8; wire ne2 = n2 != 0; wire pu2 = iv2 & ~full2; wire po2 = en1 & ne2;
  always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin wp2 <= 0; end else if (pu2) wp2 <= wp2 + 1; end
  always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin rp2 <= 0; end else if (po2) rp2 <= rp2 == 7 ? '0 : rp2 + 1'b1; end
  always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin n2 <= '0; end else n2 <= n2 + pu2 - po2; end
  always @(posedge ckb) if (pu2) m2[wp2] <= in2;
  wire [7:0] nmq2 = m2[rp2];
  logic [2:0] m3 [4];
  logic [1:0] wp3, rp3; logic [2:0] n3; wire full3 = n3 == 4; wire ne3 = n3 != 0; wire pu3 = (|gt0) & ~full3; wire po3 = en0 & ne3;
  always @(posedge clk) if (~rst_n) wp3 <= 0; else begin if (pu3) wp3 <= wp3 + 1; end
  always @(posedge clk) if (~rst_n) rp3 <= 0; else begin if (po3) rp3 <= rp3 == 3 ? '0 : rp3 + 1'b1; end
  always @(posedge clk) if (~rst_n) n3 <= '0; else begin n3 <= pu3 == po3 ? n3 : pu3 ? n3 + 1'b1 : n3 - 1'b1; end
  always @(posedge clk) if (pu3) m3[wp3] <= gt0;
  wire [2:0] nmq3 = m3[rp3];
  assign ov0 = (|gt0); assign od0 = gt0;
  assign ov1 = iv1; assign od1 = nn1;
  assign ov2 = ne3; assign od2 = nmq3;
  assign ov3 = ne3; assign od3 = nmq3;
endmodule
