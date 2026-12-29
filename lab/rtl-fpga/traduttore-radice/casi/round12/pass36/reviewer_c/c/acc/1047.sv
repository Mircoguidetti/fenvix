module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [23:0] in0,
  input logic iv1,
  input logic signed [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [6:0] od1,
  output logic ov2,
  output logic [23:0] od2,
  output logic ov3,
  output logic [23:0] od3,
  output logic ov4,
  output logic [36:0] od4,
  output logic ov5,
  output logic [15:0] od5);
  logic [23:0] m0 [2];
  logic [0:0] wp0, rp0; logic [1:0] n0; wire full0 = n0 == 2; wire ne0 = n0 != 0; wire pu0 = iv0 & ~full0; wire po0 = en0 & ne0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 == 1 ? '0 : rp0 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n0 <= '0; else begin n0 <= pu0 == po0 ? n0 : pu0 ? n0 + 1'b1 : n0 - 1'b1; end
  always @(posedge clk) if (pu0) m0[wp0] <= in0;
  wire [23:0] nmq0 = m0[rp0];
  wire signed [23:0] x1 = nmq0; logic signed [6:0] y1; wire [3:0] sh1 = cfg[7:3];
  function automatic logic signed [6:0] fs1(input logic signed [23:0] q); if (q > 24'sd63) return 63; if (q < -24'sd64) return -64; return q; endfunction wire signed [23:0] z1 = (x1 >>> sh1) + $signed({1'b0, sh1 != 0 && x1[sh1 - 1]}); always_comb y1 = fs1(z1);
  logic [23:0] gq2; for (genvar g=0;g<2;g++) begin : cg2 logic l; wire gc; always @(*) if (~clk) l = ne0 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq2[g*12 +: 12] <= g; else gq2[g*12 +: 12] <= nmq0[g*12 +: 12] + 1; end
  typedef struct packed { logic signed [5:0] x; logic [0:0] y; logic signed [16:0] z; } t3; t3 [1:0] p3; t3 o3; always_ff @(posedge clk) begin if (ne0) p3 <= {p3[0], t3'(nmq0)}; o3.x <= p3[1].x + p3[0].y; o3.y <= p3[cfg[0]].y + p3[0].x; o3.z <= p3[0].x > p3[1].z ? p3[1].z : -p3[0].y; end
  logic [4:0][23:0] m4;
  logic [2:0] wp4, rp4; logic [3:0] n4; wire full4 = n4 == 5; wire ne4 = n4 != 0; wire pu4 = ne0 & ~full4; wire po4 = en1 & ne4;
  always @(posedge clk) if (~rst_n) wp4 <= 0; else begin if (pu4) wp4 <= wp4 == 4 ? '0 : wp4 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp4 <= 0; else begin if (po4) rp4 <= rp4 == 4 ? '0 : rp4 + 1'b1; end
  always @(posedge clk) if (~rst_n) n4 <= '0; else begin n4 <= n4 + pu4 - po4; end
  always @(posedge clk) if (pu4) m4[wp4] <= gq2;
  wire [23:0] nmq4 = m4[rp4];
  logic signed [4:0] a5 [8]; logic [4:0] b5 [8]; logic signed [32:0] ac5 [8]; logic signed [36:0] s5;
  for (genvar g=0;g<8;g++) begin : mac5 assign a5[g] = gq2[(g*5) % 20 +: 5]; assign b5[g] = cfg[g%8 +: 5]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac5[g] <= 0; else begin ac5[g] <= cfg[15] ? '0 : ac5[g] - (a5[g] * b5[g]); end end
  always @* begin : acc5 integer j; s5 = ac5[0]; for (j=1;j<8;j=j+1) s5 = s5 + $signed(ac5[j]); end
  wire signed [23:0] x6 = nmq4; logic signed [15:0] y6; wire [2:0] sh6 = cfg[7:3];
  wire signed [23:0] z6 = (x6 + (sh6 == 0 ? 0 : (24'sd1 <<< (sh6 - 1)))) >>> sh6; assign y6 = (&z6[23:15] | ~|z6[23:15]) ? z6[15:0] : {z6[23], {15{~z6[23]}}};
  assign ov0 = ne0; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = ne0; assign od1 = y1;
  assign ov2 = ne0; assign od2 = gq2;
  assign ov3 = ne4; assign od3 = nmq4;
  assign ov4 = ne0; assign od4 = s5;
  assign ov5 = ne4; always_ff @(posedge clk) od5 <= y6;
endmodule
