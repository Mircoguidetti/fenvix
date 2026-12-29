module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [8:0] in0,
  input logic iv1,
  input logic [15:0] in1,
  input logic iv2,
  input logic signed [71:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [51:0] od1,
  output logic ov2,
  output logic [27:0] od2,
  output logic ov3,
  output logic [51:0] od3,
  output logic ov4,
  output logic [27:0] od4,
  output logic ov5,
  output logic [27:0] od5);
  typedef struct packed { logic [0:0] x; logic signed [0:0] y; logic signed [13:0] z; } t0; t0 [1:0] p0; t0 o0; always_ff @(posedge clk) begin if (iv1) p0 <= {p0[0], t0'(in1)}; o0.x <= p0[1].x + p0[0].y; o0.y <= p0[cfg[0]].y >>> p0[0].x; o0.z <= p0[0].x > p0[1].z ? p0[1].z : -p0[0].y; end
  logic [7:0] a1 [4]; logic [7:0] b1 [4]; logic [47:0] ac1 [4]; logic signed [51:0] s1;
  for (genvar g=0;g<4;g++) begin : mac1 assign a1[g] = o0[(g*8) % 9 +: 8]; assign b1[g] = cfg[g%8 +: 8]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac1[g] <= '0; end else if (iv1 & en0) ac1[g] <= cfg[15] ? '0 : ac1[g] - (a1[g] * b1[g]); end end
  assign s1 = ac1[0] + ac1[1] + ac1[2] + ac1[3];
  logic [3:0] a2 [8]; logic [3:0] b2 [8]; logic [23:0] ac2 [8]; logic signed [27:0] s2;
  for (genvar g=0;g<8;g++) begin : mac2 assign a2[g] = in2[(g*4) % 69 +: 4]; assign b2[g] = cfg[g%8 +: 4]; always @(posedge clk) begin ac2[g] <= cfg[15] ? '0 : ac2[g] - ((a2[g] * b2[g]) >>> cfg[2:0]); if (!rst_n) ac2[g] <= '1; end end
  always_comb begin s2 = '0; for (int j=0;j<8;j++) s2 += ac2[j]; end
  typedef enum logic [2:0] {I3=3, L3=5, X3=0, D3=6} st3_t; st3_t cs3, ns3; logic [4:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; unique case (cs3) I3: if (iv1) ns3 = L3; L3: ns3 = en0 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[4:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs3 <= I3; else begin cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [51:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= s1; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  logic tg4; logic [2:0] sy4; logic [27:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (iv2) tg4 <= ~tg4; end always @(posedge clk) if (iv2) hd4 <= s2; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge ckb) if (^sy4[2:1]) cq4 <= hd4;
  logic [3:0][27:0] m5;
  logic [1:0] wp5, rp5; logic [2:0] n5; wire full5 = n5 == 4; wire ne5 = n5 != 0; wire pu5 = (^sy4[2:1]) & ~full5; wire po5 = en2 & ne5;
  always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin wp5 <= 0; end else if (pu5) wp5 <= wp5 + 1; end
  always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin rp5 <= 0; end else if (po5) rp5 <= rp5 == 3 ? '0 : rp5 + 1'b1; end
  always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin n5 <= '0; end else n5 <= n5 + pu5 - po5; end
  always @(posedge ckb) if (pu5) m5[wp5] <= cq4;
  wire [27:0] nmq5 = m5[rp5];
  logic [27:0] gq6; for (genvar g=0;g<1;g++) begin : cg6 logic l; wire gc; always_latch if (!ckb) l = ne5 | te; assign gc = ckb & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq6[g*28 +: 28] <= g; else gq6[g*28 +: 28] <= nmq5[g*28 +: 28] + 1; end
  assign ov0 = iv1; always_ff @(posedge clk) od0 <= o0;
  assign ov1 = iv1; always_ff @(posedge clk) od1 <= s1;
  assign ov2 = iv2; assign od2 = s2;
  assign ov3 = go3; assign od3 = fd3;
  assign ov4 = (^sy4[2:1]); always_ff @(posedge ckb) od4 <= cq4;
  assign ov5 = ne5; assign od5 = gq6;
endmodule
