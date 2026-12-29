module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [15:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [51:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [51:0] od3);
  logic [3:0] lz0; logic [7:0] nn0; wire [7:0] nx0 = in0[7:0]; always_comb begin lz0 = '0; for (int j=7;j>=0;j--) begin if (nx0[j]) break; lz0 = lz0 + 1; end end assign nn0 = nx0 << lz0 >> cfg[1:0];
  logic signed [3:0] a1 [8]; logic [3:0] b1 [8]; logic signed [47:0] ac1 [8]; logic signed [51:0] s1;
  for (genvar g=0;g<8;g++) begin : mac1 assign a1[g] = nn0[(g*4) % 5 +: 4]; assign b1[g] = cfg[g%8 +: 4]; always @(posedge clk) if (~rst_n) ac1[g] <= '0; else begin ac1[g] <= cfg[15] ? '0 : ac1[g] + (a1[g] * b1[g]); end end
  assign s1 = ac1[0] + ac1[1] + ac1[2] + ac1[3] + ac1[4] + ac1[5] + ac1[6] + ac1[7];
  typedef enum logic [1:0] {I2, L2, X2, D2} st2_t; st2_t cs2, ns2; logic [7:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; case (cs2) I2: if (iv0) ns2 = L2; L2: ns2 = en0 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[7:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always @(posedge clk) if (~rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [15:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= in0; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  wire signed [51:0] x3 = s1; logic signed [7:0] y3; wire [2:0] sh3 = cfg[7:3];
  wire signed [51:0] z3 = x3 >>> sh3; assign y3 = (&z3[51:7] | ~|z3[51:7]) ? z3[7:0] : {z3[51], {7{~z3[51]}}};
  typedef enum logic [3:0] {I4=1, L4=2, X4=4, D4=8} st4_t; st4_t cs4, ns4; logic [7:0] ct4; logic go4; always_comb begin ns4 = cs4; go4 = 1'b0; case (cs4) I4: if (iv0) ns4 = L4; L4: ns4 = en0 ? X4 : L4; X4: begin go4 = 1; if (ct4 == cfg[7:0]) ns4 = D4; end D4: ns4 = I4; default: ns4 = I4; endcase end always @(posedge clk) if (~rst_n) cs4 <= I4; else begin cs4 <= ns4; end always @(posedge clk) if (cs4 == I4) ct4 <= 0; else if (go4) ct4 <= ct4 + 1; logic [51:0] fd4; always @(posedge clk) if (cs4 inside {I4, L4}) fd4 <= s1; else if (go4) fd4 <= {fd4[0], fd4} >> 1;
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= nn0;
  assign ov1 = iv0; assign od1 = s1;
  assign ov2 = iv0; always_ff @(posedge clk) od2 <= y3;
  assign ov3 = go4; assign od3 = fd4;
endmodule
