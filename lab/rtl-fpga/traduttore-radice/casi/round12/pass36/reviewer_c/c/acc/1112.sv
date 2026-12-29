module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [71:0] in0,
  input logic iv1,
  input logic [7:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [71:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [36:0] od3);
  logic [1:0] pv0; logic [71:0] pd0 [2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv0 <= 0; else begin pv0 <= {pv0[0:0], iv0}; end always @(posedge clk) begin pd0[0] <= in0; for (int j=1;j<2;j++) pd0[j] <= pd0[j-1]; end
  wire [71:0] nmq0 = pd0[1];
  (* ram_style = "block" *) logic [7:0] sm1 [0:15]; logic [3:0] wa1, ra1; logic [7:0] rq1, r21;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wa1 <= 0; else begin if (iv1) wa1 <= wa1 + 1; end
  assign ra1 = cfg[6:3];
  always @(posedge clk) begin for (int b=0;b<8;b++) if (iv1 & cfg[b]) sm1[wa1][b*1 +: 1] <= in1[b*1 +: 1]; if (en1) rq1 <= sm1[ra1]; end
  always @(posedge clk) r21 <= rq1;
  logic [7:0] mk2; wire [7:0] rq2x = rq1[7:0]; wire [7:0] hi2 = rq2x & mk2; wire [7:0] pk2 = |hi2 ? hi2 : rq2x; logic [7:0] gt2; assign gt2 = pk2 & (~pk2 + 1); always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk2 <= '1; end else if (iv1 & |gt2) mk2 <= ~(gt2 | (gt2 - 1)); end
  logic [3:0] lz3; logic [7:0] nn3; wire [7:0] nx3 = rq1[7:0]; always_comb begin lz3 = 8; for (int j=0;j<8;j++) if (nx3[j]) lz3 = 7-j; end assign nn3 = {nx3, nx3} >> (8 - lz3);
  logic signed [3:0] a4 [2]; logic [3:0] b4 [2]; logic signed [32:0] ac4 [2]; logic signed [36:0] s4;
  for (genvar g=0;g<2;g++) begin : mac4 assign a4[g] = rq1[(g*4) % 5 +: 4]; assign b4[g] = cfg[g%8 +: 4]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac4[g] <= '1; end else if (iv1) ac4[g] <= cfg[15] ? '0 : ac4[g] + ($signed(a4[g]) * $signed({1'b0, b4[g]})); end end
  always @* begin : acc4 integer j; s4 = ac4[0]; for (j=1;j<2;j=j+1) s4 = s4 + $signed(ac4[j]); end
  assign ov0 = pv0[1]; assign od0 = nmq0;
  assign ov1 = iv1; always_ff @(posedge clk) od1 <= rq1;
  assign ov2 = (|gt2); assign od2 = gt2;
  assign ov3 = iv1; always_ff @(posedge clk) od3 <= s4;
endmodule
