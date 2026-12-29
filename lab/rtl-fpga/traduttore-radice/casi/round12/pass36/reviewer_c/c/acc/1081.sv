module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [71:0] in0,
  input logic iv1,
  input logic signed [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [71:0] od0,
  output logic ov1,
  output logic [71:0] od1,
  output logic ov2,
  output logic [3:0] od2);
  logic tg0; logic [2:0] sy0; logic [71:0] hd0, cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg0 <= 0; else begin if (iv0) tg0 <= ~tg0; end always @(posedge clk) if (iv0) hd0 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy0 <= 0; else begin sy0 <= {sy0[1:0], tg0}; end always @(posedge clk) if (^sy0[2:1]) cq0 <= hd0;
  logic [6:0] lz1; logic [63:0] nn1; wire [63:0] nx1 = cq0[63:0]; always_comb begin lz1 = 64; for (int j=0;j<64;j++) if (nx1[j]) lz1 = 63-j; end assign nn1 = {nx1, nx1} >> (64 - lz1);
  logic [71:0] m2 [5];
  logic [2:0] wp2, rp2; logic [3:0] n2; wire full2 = n2 == 5; wire ne2 = n2 != 0; wire pu2 = (^sy0[2:1]) & ~full2; wire po2 = en2 & ne2;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp2 <= 0; end else if (pu2) wp2 <= wp2 == 4 ? '0 : wp2 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp2 <= 0; end else if (po2) rp2 <= rp2 == 4 ? '0 : rp2 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n2 <= '0; end else n2 <= pu2 == po2 ? n2 : pu2 ? n2 + 1'b1 : n2 - 1'b1; end
  always @(posedge clk) if (pu2) m2[wp2] <= cq0;
  wire [71:0] nmq2 = m2[rp2];
  wire signed [63:0] x3 = nn1; logic signed [3:0] y3; wire [2:0] sh3 = cfg[7:3];
  wire signed [63:0] z3 = (x3 + (sh3 == 0 ? 0 : (64'sd1 <<< (sh3 - 1)))) >>> sh3; assign y3 = (&z3[63:3] | ~|z3[63:3]) ? z3[3:0] : {z3[63], {3{~z3[63]}}};
  assign ov0 = (^sy0[2:1]); assign od0 = cq0;
  assign ov1 = ne2; assign od1 = nmq2;
  assign ov2 = (^sy0[2:1]); always_ff @(posedge clk) od2 <= y3;
endmodule
