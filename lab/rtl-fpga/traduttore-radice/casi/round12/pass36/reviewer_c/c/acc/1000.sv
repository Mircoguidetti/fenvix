module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [7:0] in0,
  input logic iv1,
  input logic [7:0] in1,
  input logic iv2,
  input logic [71:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [71:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [3:0] od3);
  (* ram_style = "block" *) logic [71:0] sm0 [0:15]; logic [3:0] wa0, ra0; logic [71:0] rq0, r20;
  always @(posedge ckb) if (~rst_n) wa0 <= 0; else begin if (iv2) wa0 <= wa0 + 1; end
  assign ra0 = cfg[6:3];
  always @(posedge ckb) begin for (int b=0;b<8;b++) if (iv2 & cfg[b]) sm0[wa0][b*9 +: 9] <= in2[b*9 +: 9]; if (en2) rq0 <= sm0[ra0]; end
  always @(posedge ckb) r20 <= rq0;
  logic [4:0] lz1; logic [15:0] nn1; wire [15:0] nx1 = r20[15:0]; always_comb begin lz1 = 16; for (int j=0;j<16;j++) if (nx1[j]) lz1 = 15-j; end assign nn1 = {nx1, nx1} >> (16 - lz1);
  logic [3:0] mk2; wire [3:0] rq2x = in2[3:0]; wire [3:0] hi2 = rq2x & mk2; wire [3:0] pk2 = |hi2 ? hi2 : rq2x; logic [3:0] gt2; assign gt2 = pk2 & (~pk2 + 1); always_ff @(posedge ckb or negedge rst_n) if (!rst_n) mk2 <= '1; else begin if (iv2 & |gt2) mk2 <= ~(gt2 | (gt2 - 1)); end
  wire signed [15:0] x3 = nn1; logic signed [3:0] y3; wire [3:0] sh3 = cfg[7:3];
  function automatic logic signed [3:0] fs3(input logic signed [15:0] q); if (q > 16'sd7) return 7; if (q < -16'sd8) return -8; return q; endfunction wire signed [15:0] z3 = x3 >>> sh3; always_comb y3 = fs3(z3);
  assign ov0 = iv2; assign od0 = r20;
  assign ov1 = iv2; always_ff @(posedge ckb) od1 <= nn1;
  assign ov2 = (|gt2); assign od2 = gt2;
  assign ov3 = iv2; assign od3 = y3;
endmodule
