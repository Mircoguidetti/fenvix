module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [39:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [39:0] od0,
  output logic ov1,
  output logic [39:0] od1,
  output logic ov2,
  output logic [39:0] od2,
  output logic ov3,
  output logic [39:0] od3);
  (* ram_style = "block" *) logic [39:0] sm0 [0:15]; logic [3:0] wa0, ra0; logic [39:0] rq0, r20;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa0 <= 0; end else if (iv0) wa0 <= wa0 + 1; end
  assign ra0 = cfg[6:3];
  always @(posedge clk) begin if (iv0) begin if (cfg[0]) sm0[wa0][4:0] <= in0[4:0]; if (cfg[1]) sm0[wa0][9:5] <= in0[9:5]; if (cfg[2]) sm0[wa0][14:10] <= in0[14:10]; if (cfg[3]) sm0[wa0][19:15] <= in0[19:15]; if (cfg[4]) sm0[wa0][24:20] <= in0[24:20]; if (cfg[5]) sm0[wa0][29:25] <= in0[29:25]; if (cfg[6]) sm0[wa0][34:30] <= in0[34:30]; if (cfg[7]) sm0[wa0][39:35] <= in0[39:35]; end if (en0) rq0 <= sm0[ra0]; end
  always @(posedge clk) r20 <= rq0;
  typedef struct packed { logic signed [15:0] x; logic [19:0] y; logic [3:0] z; } t1; t1 [1:0] p1; t1 o1; always_ff @(posedge clk) begin if (iv0) p1 <= {p1[0], t1'(rq0)}; o1.x <= p1[1].x + p1[0].y; o1.y <= p1[cfg[0]].y + p1[0].x; o1.z <= p1[0].x > p1[1].z ? p1[1].z : -p1[0].y; end
  logic [39:0] gq2; for (genvar g=0;g<2;g++) begin : cg2 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= iv0 & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc) gq2[g*20 +: 20] <= rq0[g*20 +: 20] + 1; end
  logic [3:0] pv3; logic [3:0][39:0] pd3; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv3 <= 0; end else if (en2) pv3 <= pv3 << 1 | iv0; end always @(posedge clk) if (en2) pd3 <= {pd3[2:0], 40'(gq2)};
  wire [39:0] nmq3 = pd3[3];
  logic [2:0] pv4; logic [39:0] pd4 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv4 <= 0; else begin if (en2) pv4 <= {pv4[1:0], pv3[3]}; end always @(posedge clk) if (en2) begin pd4[0] <= nmq3; for (int j=1;j<3;j++) pd4[j] <= pd4[j-1]; end
  wire [39:0] nmq4 = pd4[2];
  wire signed [39:0] x5 = nmq3; logic signed [7:0] y5; wire [2:0] sh5 = cfg[7:3];
  function automatic logic signed [7:0] fs5(input logic signed [39:0] q); if (q > 40'sd127) return 127; if (q < -40'sd128) return -128; return q; endfunction wire signed [39:0] z5 = (x5 >>> sh5) + $signed({1'b0, sh5 != 0 && x5[sh5 - 1]}); always_comb y5 = fs5(z5);
  (* ram_style = "block" *) logic [39:0] sm6 [0:3]; logic [1:0] wa6, ra6; logic [39:0] rq6, r26;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa6 <= 0; end else if (pv3[3]) wa6 <= wa6 + 1; end
  assign ra6 = cfg[4:3];
  always @(posedge clk) if (pv3[3]) begin if (cfg[0]) sm6[wa6][9:0] <= nmq3[9:0]; if (cfg[1]) sm6[wa6][19:10] <= nmq3[19:10]; if (cfg[2]) sm6[wa6][29:20] <= nmq3[29:20]; if (cfg[3]) sm6[wa6][39:30] <= nmq3[39:30]; end always @(posedge clk) if (en2) rq6 <= sm6[ra6];
  always @(posedge clk) r26 <= rq6;
  typedef struct packed { logic signed [4:0] x; logic signed [31:0] y; logic signed [2:0] z; } t7; t7 [1:0] p7; t7 o7; always_ff @(posedge clk) begin if (pv4[2]) p7 <= {p7[0], t7'(nmq4)}; o7.x <= p7[1].x + p7[0].y; o7.y <= p7[cfg[0]].y >>> p7[0].x; o7.z <= p7[0].x > p7[1].z ? p7[1].z : -p7[0].y; end
  assign ov0 = iv0; assign od0 = rq0;
  assign ov1 = iv0; always_ff @(posedge clk) od1 <= gq2;
  assign ov2 = ^rq6; assign od2 = rq6;
  assign ov3 = pv4[2]; assign od3 = o7;
endmodule
