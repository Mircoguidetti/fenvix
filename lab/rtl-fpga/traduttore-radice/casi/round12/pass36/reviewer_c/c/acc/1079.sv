module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [3:0] in0,
  input logic iv1,
  input logic signed [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [2:0] od1,
  output logic ov2,
  output logic [2:0] od2,
  output logic ov3,
  output logic [36:0] od3,
  output logic ov4,
  output logic [19:0] od4,
  output logic ov5,
  output logic [3:0] od5,
  output logic ov6,
  output logic [23:0] od6);
  typedef enum logic [3:0] {I0=1, L0=2, X0=4, D0=8} st0_t; st0_t cs0, ns0; logic [3:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; priority case (cs0) I0: if (iv1) ns0 = L0; L0: ns0 = en1 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[3:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always_ff @(posedge ckb or negedge rst_n) if (!rst_n) cs0 <= I0; else begin cs0 <= ns0; end always @(posedge ckb) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [63:0] fd0; always @(posedge ckb) if (cs0 inside {I0, L0}) fd0 <= in1; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic [2:0] mk1; wire [2:0] rq1x = in0[2:0]; wire [2:0] hi1 = rq1x & mk1; wire [2:0] pk1 = |hi1 ? hi1 : rq1x; logic [2:0] gt1; assign gt1 = pk1 & (~pk1 + 1); always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk1 <= '1; else begin if (iv0 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  logic [2:0] gq2; for (genvar g=0;g<1;g++) begin : cg2 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= (|gt1) & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc) gq2[g*3 +: 3] <= gt1[g*3 +: 3] + 1; end
  logic signed [7:0] a3 [4]; logic [7:0] b3 [4]; logic signed [32:0] ac3 [4]; logic signed [36:0] s3;
  for (genvar g=0;g<4;g++) begin : mac3 assign a3[g] = gt1[(g*8) % 1 +: 3]; assign b3[g] = cfg[g%8 +: 8]; always @(posedge clk) if (~rst_n) ac3[g] <= '1; else begin if ((|gt1)) ac3[g] <= cfg[15] ? '0 : ac3[g] + ((a3[g] * b3[g]) >>> cfg[2:0]); end end
  always @* begin : acc3 integer j; s3 = ac3[0]; for (j=1;j<4;j=j+1) s3 = s3 + $signed(ac3[j]); end
  logic [3:0] a4 [3]; logic [3:0] b4 [3]; logic [15:0] ac4 [3]; logic signed [19:0] s4;
  for (genvar g=0;g<3;g++) begin : mac4 assign a4[g] = s3[(g*4) % 34 +: 4]; assign b4[g] = cfg[g%8 +: 4]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac4[g] <= '1; end else if ((|s3[1:0])) ac4[g] <= cfg[15] ? '0 : ac4[g] + ((a4[g] * b4[g]) >>> cfg[2:0]); end end
  always @* begin : acc4 integer j; s4 = ac4[0]; for (j=1;j<3;j=j+1) s4 = s4 + $signed(ac4[j]); end
  logic [3:0] mk5; wire [3:0] rq5x = s4[3:0]; wire [3:0] hi5 = rq5x & mk5; wire [3:0] pk5 = |hi5 ? hi5 : rq5x; logic [3:0] gt5; always_comb begin gt5 = '0; for (int j=3;j>=0;j--) if (pk5[j]) gt5 = 4'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk5 <= '1; end else if ((|s4[1:0]) & |gt5) mk5 <= ~(gt5 | (gt5 - 1)); end
  logic [4:0] lz6; logic [23:0] nn6; wire [23:0] nx6 = s3[23:0]; always_comb begin lz6 = 24; for (int j=0;j<24;j++) if (nx6[j]) lz6 = 23-j; end assign nn6 = {nx6, nx6} >> (24 - lz6);
  assign ov0 = go0; always_ff @(posedge ckb) od0 <= fd0;
  assign ov1 = (|gt1); assign od1 = gt1;
  assign ov2 = (|gt1); assign od2 = gq2;
  assign ov3 = (|s3[1:0]); always_ff @(posedge clk) od3 <= s3;
  assign ov4 = (|s4[1:0]); always_ff @(posedge clk) od4 <= s4;
  assign ov5 = (|gt5); always_ff @(posedge clk) od5 <= gt5;
  assign ov6 = (|s3[1:0]); always_ff @(posedge clk) od6 <= nn6;
endmodule
