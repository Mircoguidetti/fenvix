module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [127:0] in0,
  input logic iv1,
  input logic signed [39:0] in1,
  input logic iv2,
  input logic signed [7:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [23:0] od2,
  output logic ov3,
  output logic [23:0] od3,
  output logic ov4,
  output logic [23:0] od4,
  output logic ov5,
  output logic [7:0] od5);
  typedef enum logic [2:0] {I0=3, L0=5, X0=0, D0=6} st0_t; st0_t cs0, ns0; logic [7:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; unique case (cs0) I0: if (iv2) ns0 = L0; L0: ns0 = en0 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[7:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs0 <= I0; end else cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [7:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in2; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic [2:0] pv1; logic [2:0][7:0] pd1; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv1 <= 0; end else if (en0) pv1 <= pv1 << 1 | iv2; end always @(posedge clk) if (en0) pd1 <= {pd1[1:0], 8'(in2)};
  wire [7:0] nmq1 = pd1[2];
  logic signed [4:0] a2 [2]; logic signed [4:0] b2 [2]; logic signed [19:0] ac2 [2]; logic signed [23:0] s2;
  for (genvar g=0;g<2;g++) begin : mac2 assign a2[g] = fd0[(g*5) % 4 +: 5]; assign b2[g] = cfg[g%8 +: 5]; always @(posedge clk) begin ac2[g] <= cfg[15] ? '0 : ac2[g] - (20'(a2[g]) * b2[g]); if (!rst_n) ac2[g] <= '1; end end
  always @* begin : acc2 integer j; s2 = ac2[0]; for (j=1;j<2;j=j+1) s2 = s2 + $signed(ac2[j]); end
  logic [7:0] a3 [8]; logic signed [7:0] b3 [8]; logic [19:0] ac3 [8]; logic signed [23:0] s3;
  for (genvar g=0;g<8;g++) begin : mac3 assign a3[g] = s2[(g*8) % 17 +: 8]; assign b3[g] = cfg[g%8 +: 8]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac3[g] <= '0; end else if ((|s2[1:0]) & en2) ac3[g] <= cfg[15] ? '0 : ac3[g] - ($signed(a3[g]) * $signed({1'b0, b3[g]})); end end
  always_comb begin s3 = '0; for (int j=0;j<8;j++) s3 += ac3[j]; end
  logic [4:0] lz4; logic [23:0] nn4; wire [23:0] nx4 = s2[23:0]; always_comb begin lz4 = 24; for (int j=0;j<24;j++) if (nx4[j]) lz4 = 23-j; end assign nn4 = nx4 << lz4 >> cfg[1:0];
  logic [7:0] mk5; wire [7:0] rq5x = nn4[7:0]; wire [7:0] hi5 = rq5x & mk5; wire [7:0] pk5 = |hi5 ? hi5 : rq5x; logic [7:0] gt5; assign gt5 = pk5 & -pk5; always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk5 <= '1; else begin if ((|s2[1:0]) & |gt5) mk5 <= ~(gt5 | (gt5 - 1)); end
  assign ov0 = go0; always_ff @(posedge clk) od0 <= fd0;
  assign ov1 = pv1[2]; assign od1 = nmq1;
  assign ov2 = (|s2[1:0]); assign od2 = s2;
  assign ov3 = (|s2[1:0]); always_ff @(posedge clk) od3 <= s3;
  assign ov4 = (|s2[1:0]); assign od4 = nn4;
  assign ov5 = (|gt5); assign od5 = gt5;
endmodule
