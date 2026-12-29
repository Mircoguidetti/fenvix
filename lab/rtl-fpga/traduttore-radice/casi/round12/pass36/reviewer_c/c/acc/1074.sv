module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [31:0] in0,
  input logic iv1,
  input logic signed [8:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [31:0] od0,
  output logic ov1,
  output logic [8:0] od1,
  output logic ov2,
  output logic [8:0] od2,
  output logic ov3,
  output logic [8:0] od3,
  output logic ov4,
  output logic [8:0] od4,
  output logic ov5,
  output logic [8:0] od5);
  typedef enum logic [3:0] {I0=1, L0=2, X0=4, D0=8} st0_t; st0_t cs0, ns0; logic [4:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; unique case (cs0) I0: if (iv0) ns0 = L0; L0: ns0 = en1 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[4:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs0 <= I0; end else cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [31:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in0; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic [3:0] lz1; logic [8:0] nn1; wire [8:0] nx1 = in1[8:0]; function automatic logic [3:0] fz1(input logic [8:0] x); fz1 = 9; for (int j=8;j>=0;j--) if (x[j]) return 8 - j; endfunction assign lz1 = fz1(nx1); assign nn1 = nx1 << lz1 >> cfg[1:0];
  typedef enum logic [2:0] {I2=3, L2=5, X2=0, D2=6} st2_t; st2_t cs2, ns2; logic [3:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; priority case (cs2) I2: if (iv1) ns2 = L2; L2: ns2 = en0 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[3:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs2 <= I2; end else cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [8:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= in1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  typedef struct packed { logic [1:0] x; logic signed [0:0] y; logic [5:0] z; } t3; t3 [1:0] p3; t3 o3; always_ff @(posedge clk) begin if (iv1) p3 <= {p3[0], t3'(nn1)}; o3.x <= p3[1].x + p3[0].y; o3.y <= p3[cfg[0]].y ^ p3[0].x; o3.z <= p3[0].x > p3[1].z ? p3[1].z : -p3[0].y; end
  logic [8:0] m4 [4];
  logic [1:0] wp4, rp4; logic [2:0] n4; wire full4 = n4 == 4; wire ne4 = n4 != 0; wire pu4 = iv1 & ~full4; wire po4 = en1 & ne4;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp4 <= 0; end else if (pu4) wp4 <= wp4 == 3 ? '0 : wp4 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp4 <= 0; end else if (po4) rp4 <= rp4 == 3 ? '0 : rp4 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n4 <= '0; end else n4 <= pu4 == po4 ? n4 : pu4 ? n4 + 1'b1 : n4 - 1'b1; end
  always @(posedge clk) if (pu4) m4[wp4] <= nn1;
  wire [8:0] nmq4 = m4[rp4];
  typedef enum logic [1:0] {I5, L5, X5, D5} st5_t; st5_t cs5, ns5; logic [7:0] ct5; logic go5; always_comb begin ns5 = cs5; go5 = 1'b0; priority case (cs5) I5: if (iv1) ns5 = L5; L5: ns5 = en2 ? X5 : L5; X5: begin go5 = 1; if (ct5 == cfg[7:0]) ns5 = D5; end D5: ns5 = I5; default: ns5 = I5; endcase end always @(posedge clk) if (~rst_n) cs5 <= I5; else begin cs5 <= ns5; end always @(posedge clk) if (cs5 == I5) ct5 <= 0; else if (go5) ct5 <= ct5 + 1; logic [8:0] fd5; always @(posedge clk) if (cs5 inside {I5, L5}) fd5 <= o3; else if (go5) fd5 <= {fd5[0], fd5} >> 1;
  logic [4:0] a6 [3]; logic [4:0] b6 [3]; logic [15:0] ac6 [3]; logic signed [19:0] s6;
  for (genvar g=0;g<3;g++) begin : mac6 assign a6[g] = o3[(g*5) % 5 +: 5]; assign b6[g] = cfg[g%8 +: 5]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac6[g] <= 0; else begin ac6[g] <= cfg[15] ? '0 : ac6[g] - (16'(a6[g]) * b6[g]); end end
  always @* begin : acc6 integer j; s6 = ac6[0]; for (j=1;j<3;j=j+1) s6 = s6 + $signed(ac6[j]); end
  typedef struct packed { logic signed [3:0] x; logic [3:0] y; logic signed [0:0] z; } t7; t7 [1:0] p7; t7 o7; always_ff @(posedge clk) begin if (ne4) p7 <= {p7[0], t7'(nmq4)}; o7.x <= p7[1].x + p7[0].y; o7.y <= p7[cfg[0]].y ^ p7[0].x; o7.z <= p7[0].x > p7[1].z ? p7[1].z : -p7[0].y; end
  assign ov0 = go0; always_ff @(posedge clk) od0 <= fd0;
  assign ov1 = iv1; assign od1 = nn1;
  assign ov2 = go2; assign od2 = fd2;
  assign ov3 = ne4; always_ff @(posedge clk) od3 <= nmq4;
  assign ov4 = go5; always_ff @(posedge clk) od4 <= fd5;
  assign ov5 = ne4; always_ff @(posedge clk) od5 <= o7;
endmodule
