module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [39:0] in0,
  input logic iv1,
  input logic [15:0] in1,
  input logic iv2,
  input logic signed [71:0] in2,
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
  output logic [3:0] od3,
  output logic ov4,
  output logic [15:0] od4,
  output logic ov5,
  output logic [3:0] od5,
  output logic ov6,
  output logic [3:0] od6,
  output logic ov7,
  output logic [3:0] od7);
  typedef struct packed { logic [28:0] x; logic signed [20:0] y; logic signed [21:0] z; } t0; t0 [1:0] p0; t0 o0; always_ff @(posedge ckb) begin if (iv2) p0 <= {p0[0], t0'(in2)}; o0.x <= p0[1].x + p0[0].y; o0.y <= p0[cfg[0]].y ^ p0[0].x; o0.z <= p0[0].x > p0[1].z ? p0[1].z : -p0[0].y; end
  (* ram_style = "block" *) logic [15:0] sm1 [0:15]; logic [3:0] wa1, ra1; logic [15:0] rq1, r21;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa1 <= 0; end else if (iv1) wa1 <= wa1 + 1; end
  assign ra1 = cfg[6:3] ^ wa1;
  always @(posedge clk) begin for (int b=0;b<8;b++) if (iv1 & cfg[b]) sm1[wa1][b*2 +: 2] <= in1[b*2 +: 2]; if (en2) rq1 <= sm1[ra1]; end
  always @(posedge clk) r21 <= rq1;
  wire signed [71:0] x2 = in2; logic signed [3:0] y2; wire [4:0] sh2 = cfg[7:3];
  wire signed [71:0] z2 = (x2 + (sh2 == 0 ? 0 : (72'sd1 <<< (sh2 - 1)))) >>> sh2; always_comb if (z2 > 7) y2 = 7; else if (z2 < -8) y2 = {1'b1, {3{1'b0}}}; else y2 = z2[3:0];
  typedef enum logic [3:0] {I4=1, L4=2, X4=4, D4=8} st4_t; st4_t cs4, ns4; logic [7:0] ct4; logic go4; always_comb begin ns4 = cs4; go4 = 1'b0; unique case (cs4) I4: if (iv1) ns4 = L4; L4: ns4 = en1 ? X4 : L4; X4: begin go4 = 1; if (ct4 == cfg[7:0]) ns4 = D4; end D4: ns4 = I4; default: ns4 = I4; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs4 <= I4; else begin cs4 <= ns4; end always @(posedge clk) if (cs4 == I4) ct4 <= 0; else if (go4) ct4 <= ct4 + 1; logic [15:0] fd4; always @(posedge clk) if (cs4 inside {I4, L4}) fd4 <= rq1; else if (go4) fd4 <= {fd4[0], fd4} >> 1;
  logic [3:0] gq5; for (genvar g=0;g<2;g++) begin : cg5 logic l; wire gc; always @(*) if (~ckb) l = iv2 | te; assign gc = ckb & l; always_ff @(posedge gc) gq5[g*2 +: 2] <= y2[g*2 +: 2] ; end
  (* ram_style = "block" *) logic [3:0] sm6 [16]; logic [3:0] wa6, ra6; logic [3:0] rq6, r26;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wa6 <= 0; else begin if (iv2) wa6 <= wa6 + 1; end
  assign ra6 = cfg[6:3];
  always @(posedge ckb) begin if (iv2) sm6[wa6] <= gq5; if (en1) rq6 <= sm6[ra6]; end
  always @(posedge ckb) r26 <= rq6;
  assign ov0 = iv2; always_ff @(posedge ckb) od0 <= o0;
  assign ov1 = iv1; assign od1 = rq1;
  assign ov2 = iv2; assign od2 = y2;
  assign ov3 = iv2; assign od3 = y2;
  assign ov4 = go4; assign od4 = fd4;
  assign ov5 = iv2; assign od5 = gq5;
  assign ov6 = ^rq6; assign od6 = rq6;
  assign ov7 = ^rq6; always_ff @(posedge ckb) od7 <= rq6;
endmodule
