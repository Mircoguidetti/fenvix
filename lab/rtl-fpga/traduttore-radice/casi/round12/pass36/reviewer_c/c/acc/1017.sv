module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [39:0] in0,
  input logic iv1,
  input logic [31:0] in1,
  input logic iv2,
  input logic [23:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [31:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [31:0] od2,
  output logic ov3,
  output logic [23:0] od3,
  output logic ov4,
  output logic [3:0] od4,
  output logic ov5,
  output logic [3:0] od5);
  typedef enum logic [2:0] {I0=3, L0=5, X0=0, D0=6} st0_t; st0_t cs0, ns0; logic [4:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; priority case (cs0) I0: if (iv1) ns0 = L0; L0: ns0 = en2 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[4:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always @(posedge clk) if (~rst_n) cs0 <= I0; else begin cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [31:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in1; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic [7:0] mk1; wire [7:0] rq1x = in2[7:0]; wire [7:0] hi1 = rq1x & mk1; wire [7:0] pk1 = |hi1 ? hi1 : rq1x; logic [7:0] gt1; assign gt1 = pk1 & -pk1; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk1 <= '1; end else if (iv2 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  typedef enum logic [3:0] {I2=1, L2=2, X2=4, D2=8} st2_t; st2_t cs2, ns2; logic [3:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; case (cs2) I2: if ((|gt1)) ns2 = L2; L2: ns2 = en2 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[3:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [7:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= gt1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  logic [31:0] gq3; for (genvar g=0;g<1;g++) begin : cg3 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= go0 & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq3[g*32 +: 32] <= g; else gq3[g*32 +: 32] <= fd0[g*32 +: 32] ^ gq3[g*32 +: 32]; end
  wire signed [7:0] x4 = fd2; logic signed [3:0] y4; wire [4:0] sh4 = cfg[7:3];
  wire signed [7:0] z4 = (x4 + (sh4 == 0 ? 0 : (8'sd1 <<< (sh4 - 1)))) >>> sh4; assign y4 = (&z4[7:3] | ~|z4[7:3]) ? z4[3:0] : {z4[7], {3{~z4[7]}}};
  logic [2:0] mk5; wire [2:0] rq5x = y4[2:0]; wire [2:0] hi5 = rq5x & mk5; wire [2:0] pk5 = |hi5 ? hi5 : rq5x; logic [2:0] gt5; assign gt5 = pk5 & (~pk5 + 1); always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk5 <= '1; else begin if (go2 & |gt5) mk5 <= ~(gt5 | (gt5 - 1)); end
  logic [4:0] lz6; logic [23:0] nn6; wire [23:0] nx6 = gq3[23:0]; function automatic logic [4:0] fz6(input logic [23:0] x); fz6 = 24; for (int j=23;j>=0;j--) if (x[j]) return 23 - j; endfunction assign lz6 = fz6(nx6); assign nn6 = nx6 << lz6 >> cfg[1:0];
  assign ov0 = go0; assign od0 = fd0;
  assign ov1 = go2; always_ff @(posedge clk) od1 <= fd2;
  assign ov2 = go0; assign od2 = gq3;
  assign ov3 = go0; assign od3 = nn6;
  assign ov4 = go2; assign od4 = y4;
  assign ov5 = go2; always_ff @(posedge clk) od5 <= y4;
endmodule
