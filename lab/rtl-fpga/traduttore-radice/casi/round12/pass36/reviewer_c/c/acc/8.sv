module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [8:0] in0,
  input logic iv1,
  input logic [7:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [3:0] od3,
  output logic ov4,
  output logic [3:0] od4);
  logic [3:0] lz0; logic [7:0] nn0; wire [7:0] nx0 = in0[7:0]; always_comb begin lz0 = '0; for (int j=7;j>=0;j--) begin if (nx0[j]) break; lz0 = lz0 + 1; end end assign nn0 = nx0 << lz0 >> cfg[1:0];
  typedef struct packed { logic signed [1:0] x; logic [3:0] y; logic signed [1:0] z; } t1; t1 [1:0] p1; t1 o1; always_ff @(posedge clk) begin if (iv1) p1 <= {p1[0], t1'(in1)}; o1.x <= p1[1].x + p1[0].y; o1.y <= p1[cfg[0]].y >>> p1[0].x; o1.z <= p1[0].x > p1[1].z ? p1[1].z : -p1[0].y; end
  logic [3:0] lz2; logic [7:0] nn2; wire [7:0] nx2 = o1[7:0]; always_comb begin lz2 = '0; for (int j=7;j>=0;j--) begin if (nx2[j]) break; lz2 = lz2 + 1; end end assign nn2 = {nx2, nx2} >> (8 - lz2);
  wire signed [7:0] x3 = o1; logic signed [3:0] y3; wire [3:0] sh3 = cfg[7:3];
  wire signed [7:0] z3 = (x3 >>> sh3) + $signed({1'b0, sh3 != 0 && x3[sh3 - 1]}); assign y3 = (&z3[7:3] | ~|z3[7:3]) ? z3[3:0] : {z3[7], {3{~z3[7]}}};
  logic tg4; logic [2:0] sy4; logic [7:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (iv1) tg4 <= ~tg4; end always @(posedge clk) if (iv1) hd4 <= o1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  logic [3:0] pv5; logic [3:0] pd5 [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv5 <= 0; else begin pv5 <= {pv5[2:0], iv1}; end always @(posedge clk) begin pd5[0] <= y3; for (int j=1;j<4;j++) pd5[j] <= pd5[j-1]; end
  wire [3:0] nmq5 = pd5[3];
  typedef enum logic [2:0] {I6=3, L6=5, X6=0, D6=6} st6_t; st6_t cs6, ns6; logic [3:0] ct6; logic go6; always_comb begin ns6 = cs6; go6 = 1'b0; unique case (cs6) I6: if (iv1) ns6 = L6; L6: ns6 = en2 ? X6 : L6; X6: begin go6 = 1; if (ct6 == cfg[3:0]) ns6 = D6; end D6: ns6 = I6; default: ns6 = I6; endcase end always @(posedge clk) if (~rst_n) cs6 <= I6; else begin cs6 <= ns6; end always @(posedge clk) if (cs6 == I6) ct6 <= 0; else if (go6) ct6 <= ct6 + 1; logic [3:0] fd6; always @(posedge clk) if (cs6 inside {I6, L6}) fd6 <= y3; else if (go6) fd6 <= {fd6[0], fd6} >> 1;
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= nn0;
  assign ov1 = iv1; assign od1 = nn2;
  assign ov2 = iv1; assign od2 = y3;
  assign ov3 = pv5[3]; always_ff @(posedge clk) od3 <= nmq5;
  assign ov4 = go6; assign od4 = fd6;
endmodule
