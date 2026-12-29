module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [63:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [27:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3,
  output logic ov4,
  output logic [15:0] od4);
  logic [1:0] pv0; logic [63:0] pd0 [2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv0 <= 0; else begin if (en0) pv0 <= {pv0[0:0], iv0}; end always @(posedge clk) if (en0) begin pd0[0] <= in0; for (int j=1;j<2;j++) pd0[j] <= pd0[j-1]; end
  wire [63:0] nmq0 = pd0[1];
  logic signed [3:0] a1 [4]; logic [3:0] b1 [4]; logic signed [19:0] ac1 [4]; logic signed [23:0] s1;
  for (genvar g=0;g<4;g++) begin : mac1 assign a1[g] = nmq0[(g*4) % 61 +: 4]; assign b1[g] = cfg[g%8 +: 4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac1[g] <= 0; else begin if (pv0[1]) ac1[g] <= cfg[15] ? '0 : ac1[g] + (20'(a1[g]) * b1[g]); end end
  always @* begin : acc1 integer j; s1 = ac1[0]; for (j=1;j<4;j=j+1) s1 = s1 + $signed(ac1[j]); end
  logic [4:0] lz2; logic [27:0] nn2; wire [27:0] nx2 = nmq0[27:0]; always_comb begin lz2 = '0; for (int j=27;j>=0;j--) begin if (nx2[j]) break; lz2 = lz2 + 1; end end assign nn2 = nx2 << lz2 >> cfg[1:0];
  logic [4:0] lz3; logic [27:0] nn3; wire [27:0] nx3 = nn2[27:0]; function automatic logic [4:0] fz3(input logic [27:0] x); fz3 = 28; for (int j=27;j>=0;j--) if (x[j]) return 27 - j; endfunction assign lz3 = fz3(nx3); assign nn3 = nx3 << lz3;
  logic [27:0] gq4; for (genvar g=0;g<4;g++) begin : cg4 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= pv0[1] & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc) gq4[g*7 +: 7] <= nn2[g*7 +: 7] ; end
  wire signed [27:0] x5 = gq4; logic signed [15:0] y5; wire [2:0] sh5 = cfg[7:3];
  wire signed [27:0] z5 = x5 >>> sh5; always_comb if (z5 > 32767) y5 = 32767; else if (z5 < -32768) y5 = {1'b1, {15{1'b0}}}; else y5 = z5[15:0];
  logic [7:0] a6 [2]; logic [7:0] b6 [2]; logic [11:0] ac6 [2]; logic signed [15:0] s6;
  for (genvar g=0;g<2;g++) begin : mac6 assign a6[g] = nn3[(g*8) % 21 +: 8]; assign b6[g] = cfg[g%8 +: 8]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac6[g] <= 0; end else ac6[g] <= cfg[15] ? '0 : ac6[g] - (a6[g] * b6[g]); end end
  always_comb begin s6 = '0; for (int j=0;j<2;j++) s6 += ac6[j]; end
  assign ov0 = pv0[1]; assign od0 = nmq0;
  assign ov1 = pv0[1]; assign od1 = nn2;
  assign ov2 = pv0[1]; assign od2 = y5;
  assign ov3 = (|s6[1:0]); assign od3 = s6;
  assign ov4 = (|s6[1:0]); assign od4 = s6;
endmodule
