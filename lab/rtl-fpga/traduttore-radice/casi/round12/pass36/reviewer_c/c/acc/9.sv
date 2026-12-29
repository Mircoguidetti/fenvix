module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [23:0] in0,
  input logic iv1,
  input logic signed [3:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [23:0] od1,
  output logic ov2,
  output logic [2:0] od2,
  output logic ov3,
  output logic [2:0] od3,
  output logic ov4,
  output logic [2:0] od4,
  output logic ov5,
  output logic [2:0] od5);
  logic tg0; logic [2:0] sy0; logic [23:0] hd0, cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg0 <= 0; else begin if (iv0) tg0 <= ~tg0; end always @(posedge clk) if (iv0) hd0 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy0 <= 0; else begin sy0 <= {sy0[1:0], tg0}; end always @(posedge clk) if (^sy0[2:1]) cq0 <= hd0;
  typedef enum logic [2:0] {I1=3, L1=5, X1=0, D1=6} st1_t; st1_t cs1, ns1; logic [3:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; case (cs1) I1: if (iv0) ns1 = L1; L1: ns1 = en0 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[3:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge clk) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [23:0] fd1; always @(posedge clk) if (cs1 inside {I1, L1}) fd1 <= in0; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  logic [2:0] mk2; wire [2:0] rq2x = in1[2:0]; wire [2:0] hi2 = rq2x & mk2; wire [2:0] pk2 = |hi2 ? hi2 : rq2x; logic [2:0] gt2; assign gt2 = pk2 & (~pk2 + 1); always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk2 <= '1; end else if (iv1 & |gt2) mk2 <= ~(gt2 | (gt2 - 1)); end
  logic [23:0] gq3; for (genvar g=0;g<1;g++) begin : cg3 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= (^sy0[2:1]) & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq3[g*24 +: 24] <= g; else gq3[g*24 +: 24] <= cq0[g*24 +: 24] ^ gq3[g*24 +: 24]; end
  (* ram_style = "block" *) logic [2:0] sm4 [0:31]; logic [4:0] wa4, ra4; logic [2:0] rq4, r24;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa4 <= 0; end else if ((|gt2)) wa4 <= wa4 + 1; end
  assign ra4 = cfg[7:3];
  always @(posedge clk) begin if ((|gt2)) sm4[wa4] <= gt2; if (en0) rq4 <= sm4[ra4]; end
  always @(posedge clk) r24 <= rq4;
  logic [1:0] lz5; logic [2:0] nn5; wire [2:0] nx5 = gt2[2:0]; function automatic logic [1:0] fz5(input logic [2:0] x); fz5 = 3; for (int j=2;j>=0;j--) if (x[j]) return 2 - j; endfunction assign lz5 = fz5(nx5); assign nn5 = nx5 << lz5;
  (* ram_style = "block" *) logic [2:0] sm6 [0:7]; logic [2:0] wa6, ra6; logic [2:0] rq6, r26;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa6 <= 0; end else if ((|gt2)) wa6 <= wa6 + 1; end
  assign ra6 = cfg[5:3];
  always @(posedge clk) begin if ((|gt2)) sm6[wa6] <= nn5; if (en2) rq6 <= sm6[ra6]; end
  always @(posedge clk) r26 <= rq6;
  assign ov0 = (^sy0[2:1]); assign od0 = cq0;
  assign ov1 = go1; always_ff @(posedge clk) od1 <= fd1;
  assign ov2 = ^rq4; assign od2 = r24;
  assign ov3 = (|gt2); assign od3 = nn5;
  assign ov4 = (|gt2); assign od4 = rq6;
  assign ov5 = (|gt2); always_ff @(posedge clk) od5 <= rq6;
endmodule
