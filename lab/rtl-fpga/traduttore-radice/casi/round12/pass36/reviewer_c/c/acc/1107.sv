module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [39:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [36:0] od0,
  output logic ov1,
  output logic [4:0] od1,
  output logic ov2,
  output logic [35:0] od2,
  output logic ov3,
  output logic [36:0] od3);
  logic [4:0] a0 [4]; logic signed [4:0] b0 [4]; logic [32:0] ac0 [4]; logic signed [36:0] s0;
  for (genvar g=0;g<4;g++) begin : mac0 assign a0[g] = in0[(g*5) % 36 +: 5]; assign b0[g] = cfg[g%8 +: 5]; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin ac0[g] <= '1; end else if (iv0 & en0) ac0[g] <= cfg[15] ? '0 : ac0[g] - (cfg[4] ? a0[g] * b0[g] : a0[g] - b0[g]); end end
  always_comb begin s0 = '0; for (int j=0;j<4;j++) s0 += ac0[j]; end
  logic [3:0] lz1; logic [7:0] nn1; wire [7:0] nx1 = in0[7:0]; function automatic logic [3:0] fz1(input logic [7:0] x); fz1 = 8; for (int j=7;j>=0;j--) if (x[j]) return 7 - j; endfunction assign lz1 = fz1(nx1); assign nn1 = nx1 << lz1;
  logic [2:0] pv2; logic [36:0] pd2 [3]; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) pv2 <= 0; else begin pv2 <= {pv2[1:0], iv0}; end always @(posedge ckb) begin pd2[0] <= s0; for (int j=1;j<3;j++) pd2[j] <= pd2[j-1]; end
  wire [36:0] nmq2 = pd2[2];
  logic [4:0] mk3; wire [4:0] rq3x = nn1[4:0]; wire [4:0] hi3 = rq3x & mk3; wire [4:0] pk3 = |hi3 ? hi3 : rq3x; logic [4:0] gt3; assign gt3 = pk3 & -pk3; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin mk3 <= '1; end else if (iv0 & |gt3) mk3 <= ~(gt3 | (gt3 - 1)); end
  logic [35:0] gq4; for (genvar g=0;g<2;g++) begin : cg4 logic l; wire gc; always @(*) if (~ckb) l = pv2[2] | te; assign gc = ckb & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq4[g*18 +: 18] <= g; else gq4[g*18 +: 18] <= nmq2[g*18 +: 18] ^ gq4[g*18 +: 18]; end
  logic [5:0] lz5; logic [36:0] nn5; wire [36:0] nx5 = nmq2[36:0]; function automatic logic [5:0] fz5(input logic [36:0] x); fz5 = 37; for (int j=36;j>=0;j--) if (x[j]) return 36 - j; endfunction assign lz5 = fz5(nx5); assign nn5 = nx5 << lz5;
  assign ov0 = iv0; assign od0 = s0;
  assign ov1 = (|gt3); assign od1 = gt3;
  assign ov2 = pv2[2]; assign od2 = gq4;
  assign ov3 = pv2[2]; assign od3 = nn5;
endmodule
