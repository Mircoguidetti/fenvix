module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [7:0] in0,
  input logic iv1,
  input logic signed [7:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [36:0] od3,
  output logic ov4,
  output logic [7:0] od4,
  output logic ov5,
  output logic [36:0] od5,
  output logic ov6,
  output logic [36:0] od6);
  typedef enum logic [1:0] {I0, L0, X0, D0} st0_t; st0_t cs0, ns0; logic [3:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; priority case (cs0) I0: if (iv1) ns0 = L0; L0: ns0 = en0 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[3:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always @(posedge clk) if (~rst_n) cs0 <= I0; else begin cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [7:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in1; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  typedef enum logic [3:0] {I2=1, L2=2, X2=4, D2=8} st2_t; st2_t cs2, ns2; logic [4:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; priority case (cs2) I2: if (go0) ns2 = L2; L2: ns2 = en0 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[4:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always @(posedge clk) if (~rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [7:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= fd0; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  logic [7:0] a3 [3]; logic signed [7:0] b3 [3]; logic [32:0] ac3 [3]; logic signed [36:0] s3;
  for (genvar g=0;g<3;g++) begin : mac3 assign a3[g] = fd0[(g*8) % 1 +: 8]; assign b3[g] = cfg[g%8 +: 8]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac3[g] <= 0; else begin ac3[g] <= cfg[15] ? '0 : ac3[g] - (a3[g] * b3[g]); end end
  always @* begin : acc3 integer j; s3 = ac3[0]; for (j=1;j<3;j=j+1) s3 = s3 + $signed(ac3[j]); end
  logic signed [3:0] a4 [8]; logic [3:0] b4 [8]; logic signed [19:0] ac4 [8]; logic signed [23:0] s4;
  for (genvar g=0;g<8;g++) begin : mac4 assign a4[g] = fd0[(g*4) % 5 +: 4]; assign b4[g] = cfg[g%8 +: 4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac4[g] <= '0; else begin if (go0 & en2) ac4[g] <= cfg[15] ? '0 : ac4[g] - ((a4[g] * b4[g]) >>> cfg[2:0]); end end
  always @* begin : acc4 integer j; s4 = ac4[0]; for (j=1;j<8;j=j+1) s4 = s4 + $signed(ac4[j]); end
  logic [7:0] gq5; for (genvar g=0;g<1;g++) begin : cg5 logic l; wire gc; always @(*) if (~clk) l = go2 | te; assign gc = clk & l; always_ff @(posedge gc) gq5[g*8 +: 8] <= fd2[g*8 +: 8] + 1; end
  logic [1:0] pv6; logic [36:0] pd6 [2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv6 <= 0; else begin pv6 <= {pv6[0:0], go0}; end always @(posedge clk) begin pd6[0] <= s3; for (int j=1;j<2;j++) pd6[j] <= pd6[j-1]; end
  wire [36:0] nmq6 = pd6[1];
  assign ov0 = go0; assign od0 = fd0;
  assign ov1 = go0; always_ff @(posedge clk) od1 <= fd0;
  assign ov2 = go2; always_ff @(posedge clk) od2 <= fd2;
  assign ov3 = go0; always_ff @(posedge clk) od3 <= s3;
  assign ov4 = go2; assign od4 = gq5;
  assign ov5 = pv6[1]; assign od5 = nmq6;
  assign ov6 = pv6[1]; assign od6 = nmq6;
endmodule
