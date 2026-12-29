module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [39:0] in0,
  input logic iv1,
  input logic signed [8:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [8:0] od1,
  output logic ov2,
  output logic [8:0] od2,
  output logic ov3,
  output logic [7:0] od3,
  output logic ov4,
  output logic [8:0] od4,
  output logic ov5,
  output logic [8:0] od5,
  output logic ov6,
  output logic [8:0] od6);
  logic [7:0] gq0; for (genvar g=0;g<2;g++) begin : cg0 logic l; wire gc; always_latch if (!clk) l = iv1 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq0[g*4 +: 4] <= g; else gq0[g*4 +: 4] <= in1[g*4 +: 4] ; end
  logic [8:0] m1 [5];
  logic [2:0] wp1, rp1; logic [3:0] n1; wire full1 = n1 == 5; wire ne1 = n1 != 0; wire pu1 = iv1 & ~full1; wire po1 = en2 & ne1;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp1 <= 0; end else if (pu1) wp1 <= wp1 == 4 ? '0 : wp1 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp1 <= 0; end else if (po1) rp1 <= rp1 == 4 ? '0 : rp1 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n1 <= '0; end else n1 <= pu1 == po1 ? n1 : pu1 ? n1 + 1'b1 : n1 - 1'b1; end
  always @(posedge clk) if (pu1) m1[wp1] <= in1;
  wire [8:0] nmq1 = m1[rp1];
  typedef enum logic [1:0] {I2, L2, X2, D2} st2_t; st2_t cs2, ns2; logic [4:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; case (cs2) I2: if (ne1) ns2 = L2; L2: ns2 = en0 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[4:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [8:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= nmq1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  logic [3:0][7:0] m3;
  logic [1:0] wp3, rp3; logic [2:0] n3; wire full3 = n3 == 4; wire ne3 = n3 != 0; wire pu3 = iv1 & ~full3; wire po3 = en1 & ne3;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp3 <= 0; else begin if (pu3) wp3 <= wp3 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp3 <= 0; else begin if (po3) rp3 <= rp3 == 3 ? '0 : rp3 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n3 <= '0; else begin n3 <= pu3 == po3 ? n3 : pu3 ? n3 + 1'b1 : n3 - 1'b1; end
  always @(posedge clk) if (pu3) m3[wp3] <= gq0;
  wire [7:0] nmq3 = m3[rp3];
  logic tg4; logic [2:0] sy4; logic [8:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (ne1) tg4 <= ~tg4; end always @(posedge clk) if (ne1) hd4 <= nmq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  logic [1:0] pv5; logic [1:0][8:0] pd5; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv5 <= 0; end else if (en0) pv5 <= pv5 << 1 | go2; end always @(posedge clk) if (en0) pd5 <= {pd5[0:0], 9'(fd2)};
  wire [8:0] nmq5 = pd5[1];
  assign ov0 = iv1; assign od0 = gq0;
  assign ov1 = ne1; assign od1 = nmq1;
  assign ov2 = go2; always_ff @(posedge clk) od2 <= fd2;
  assign ov3 = ne3; always_ff @(posedge clk) od3 <= nmq3;
  assign ov4 = (^sy4[2:1]); always_ff @(posedge clk) od4 <= cq4;
  assign ov5 = pv5[1]; assign od5 = nmq5;
  assign ov6 = pv5[1]; always_ff @(posedge clk) od6 <= nmq5;
endmodule
