module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [15:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [3:0] od3,
  output logic ov4,
  output logic [15:0] od4,
  output logic ov5,
  output logic [3:0] od5);
  logic [4:0] lz0; logic [15:0] nn0; wire [15:0] nx0 = in0[15:0]; always_comb begin lz0 = '0; for (int j=15;j>=0;j--) begin if (nx0[j]) break; lz0 = lz0 + 1; end end assign nn0 = nx0 << lz0 >> cfg[1:0];
  wire signed [15:0] x1 = nn0; logic signed [3:0] y1; wire [3:0] sh1 = cfg[7:3];
  function automatic logic signed [3:0] fs1(input logic signed [15:0] q); if (q > 16'sd7) return 7; if (q < -16'sd8) return -8; return q; endfunction wire signed [15:0] z1 = (x1 >>> sh1) + $signed({1'b0, sh1 != 0 && x1[sh1 - 1]}); always_comb y1 = fs1(z1);
  logic [2:0] pv2; logic [3:0] pd2 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv2 <= 0; else begin pv2 <= {pv2[1:0], iv0}; end always @(posedge clk) begin pd2[0] <= y1; for (int j=1;j<3;j++) pd2[j] <= pd2[j-1]; end
  wire [3:0] nmq2 = pd2[2];
  typedef struct packed { logic signed [4:0] x; logic [0:0] y; logic signed [9:0] z; } t3; t3 [1:0] p3; t3 o3; always_ff @(posedge clk) begin if (iv0) p3 <= {p3[0], t3'(nn0)}; o3.x <= p3[1].x + p3[0].y; o3.y <= p3[cfg[0]].y ^ p3[0].x; o3.z <= p3[0].x > p3[1].z ? p3[1].z : -p3[0].y; end
  (* ram_style = "block" *) logic [3:0] sm4 [0:15]; logic [3:0] wa4, ra4; logic [3:0] rq4, r24;
  always @(posedge clk) if (~rst_n) wa4 <= 0; else begin if (pv2[2]) wa4 <= wa4 + 1; end
  assign ra4 = cfg[6:3] ^ wa4;
  always @(posedge clk) begin if (pv2[2]) sm4[wa4] <= nmq2; if (en0) rq4 <= sm4[ra4]; end
  always @(posedge clk) r24 <= rq4;
  logic [3:0] gq5; for (genvar g=0;g<1;g++) begin : cg5 logic l; wire gc; always_latch if (!clk) l = ^rq4 | te; assign gc = clk & l; always_ff @(posedge gc) gq5[g*4 +: 4] <= r24[g*4 +: 4] ^ gq5[g*4 +: 4]; end
  logic [15:0] m6 [4];
  logic [1:0] wp6, rp6; logic [2:0] n6; wire full6 = n6 == 4; wire ne6 = n6 != 0; wire pu6 = iv0 & ~full6; wire po6 = en0 & ne6;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp6 <= 0; end else if (pu6) wp6 <= wp6 + 1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp6 <= 0; end else if (po6) rp6 <= rp6 == 3 ? '0 : rp6 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n6 <= '0; end else n6 <= n6 + pu6 - po6; end
  always @(posedge clk) if (pu6) m6[wp6] <= o3;
  wire [15:0] nmq6 = m6[rp6];
  logic [2:0] pv7; logic [3:0] pd7 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv7 <= 0; else begin if (en2) pv7 <= {pv7[1:0], ^rq4}; end always @(posedge clk) if (en2) begin pd7[0] <= r24; for (int j=1;j<3;j++) pd7[j] <= pd7[j-1]; end
  wire [3:0] nmq7 = pd7[2];
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= nn0;
  assign ov1 = iv0; assign od1 = y1;
  assign ov2 = ^rq4; assign od2 = r24;
  assign ov3 = ^rq4; assign od3 = gq5;
  assign ov4 = ne6; assign od4 = nmq6;
  assign ov5 = pv7[2]; assign od5 = nmq7;
endmodule
