module t(
  input logic clk,
  input logic ckb,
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
  output logic [15:0] od1,
  output logic ov2,
  output logic [27:0] od2,
  output logic ov3,
  output logic [27:0] od3,
  output logic ov4,
  output logic [27:0] od4);
  typedef enum logic [2:0] {I0=3, L0=5, X0=0, D0=6} st0_t; st0_t cs0, ns0; logic [4:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; case (cs0) I0: if (iv0) ns0 = L0; L0: ns0 = en1 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[4:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always_ff @(posedge ckb or negedge rst_n) if (!rst_n) cs0 <= I0; else begin cs0 <= ns0; end always @(posedge ckb) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [39:0] fd0; always @(posedge ckb) if (cs0 inside {I0, L0}) fd0 <= in0; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic tg1; logic [2:0] sy1; logic [39:0] hd1, cq1; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if (iv0) tg1 <= ~tg1; end always @(posedge ckb) if (iv0) hd1 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge clk) if (^sy1[2:1]) cq1 <= hd1;
  logic signed [3:0] a2 [8]; logic [3:0] b2 [8]; logic signed [11:0] ac2 [8]; logic signed [15:0] s2;
  for (genvar g=0;g<8;g++) begin : mac2 assign a2[g] = cq1[(g*4) % 37 +: 4]; assign b2[g] = cfg[g%8 +: 4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac2[g] <= '0; else begin if ((^sy1[2:1])) ac2[g] <= cfg[15] ? '0 : ac2[g] - ((a2[g] * b2[g]) >>> cfg[2:0]); end end
  always_comb begin s2 = '0; for (int j=0;j<8;j++) s2 += ac2[j]; end
  logic signed [7:0] a3 [8]; logic [7:0] b3 [8]; logic signed [23:0] ac3 [8]; logic signed [27:0] s3;
  for (genvar g=0;g<8;g++) begin : mac3 assign a3[g] = s2[(g*8) % 9 +: 8]; assign b3[g] = cfg[g%8 +: 8]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac3[g] <= '1; end else if ((|s2[1:0])) ac3[g] <= cfg[15] ? '0 : ac3[g] - (24'(a3[g]) * b3[g]); end end
  always_comb begin s3 = '0; for (int j=0;j<8;j++) s3 += ac3[j]; end
  typedef struct packed { logic [6:0] x; logic signed [1:0] y; logic [6:0] z; } t4; t4 [1:0] p4; t4 o4; always_ff @(posedge clk) begin if ((|s2[1:0])) p4 <= {p4[0], t4'(s2)}; o4.x <= p4[1].x + p4[0].y; o4.y <= p4[cfg[0]].y ^ p4[0].x; o4.z <= p4[0].x > p4[1].z ? p4[1].z : -p4[0].y; end
  logic [15:0] gq5; for (genvar g=0;g<4;g++) begin : cg5 logic l; wire gc; always @(*) if (~clk) l = (|s2[1:0]) | te; assign gc = clk & l; always_ff @(posedge gc) gq5[g*4 +: 4] <= o4[g*4 +: 4] + 1; end
  (* ram_style = "block" *) logic [27:0] sm6 [16]; logic [3:0] wa6, ra6; logic [27:0] rq6, r26;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa6 <= 0; end else if ((|s3[1:0])) wa6 <= wa6 + 1; end
  assign ra6 = cfg[6:3] ^ wa6;
  always @(posedge clk) if ((|s3[1:0])) sm6[wa6] <= s3; always @(posedge clk) if (en2) rq6 <= sm6[ra6];
  always @(posedge clk) r26 <= rq6;
  assign ov0 = go0; assign od0 = fd0;
  assign ov1 = (|s2[1:0]); assign od1 = s2;
  assign ov2 = (|s3[1:0]); assign od2 = s3;
  assign ov3 = (|s3[1:0]); always_ff @(posedge clk) od3 <= r26;
  assign ov4 = (|s3[1:0]); assign od4 = r26;
endmodule
