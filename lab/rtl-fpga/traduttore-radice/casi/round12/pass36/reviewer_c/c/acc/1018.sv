module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [7:0] in0,
  input logic iv1,
  input logic signed [15:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [36:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [7:0] od3,
  output logic ov4,
  output logic [7:0] od4);
  logic [3:0] lz0; logic [7:0] nn0; wire [7:0] nx0 = in0[7:0]; function automatic logic [3:0] fz0(input logic [7:0] x); fz0 = 8; for (int j=7;j>=0;j--) if (x[j]) return 7 - j; endfunction assign lz0 = fz0(nx0); assign nn0 = nx0 << lz0;
  logic [3:0] a1 [8]; logic [3:0] b1 [8]; logic [32:0] ac1 [8]; logic signed [36:0] s1;
  for (genvar g=0;g<8;g++) begin : mac1 assign a1[g] = in1[(g*4) % 13 +: 4]; assign b1[g] = cfg[g%8 +: 4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac1[g] <= '1; else begin ac1[g] <= cfg[15] ? '0 : ac1[g] - (33'(a1[g]) * b1[g]); end end
  assign s1 = ac1[0] + ac1[1] + ac1[2] + ac1[3] + ac1[4] + ac1[5] + ac1[6] + ac1[7];
  logic [7:0] m2 [2];
  logic [0:0] wp2, rp2; logic [1:0] n2; wire full2 = n2 == 2; wire ne2 = n2 != 0; wire pu2 = iv0 & ~full2; wire po2 = en0 & ne2;
  always @(posedge clk) if (~rst_n) wp2 <= 0; else begin if (pu2) wp2 <= wp2 + 1; end
  always @(posedge clk) if (~rst_n) rp2 <= 0; else begin if (po2) rp2 <= rp2 == 1 ? '0 : rp2 + 1'b1; end
  always @(posedge clk) if (~rst_n) n2 <= '0; else begin n2 <= n2 + pu2 - po2; end
  always @(posedge clk) if (pu2) m2[wp2] <= nn0;
  wire [7:0] nmq2 = m2[rp2];
  (* ram_style = "block" *) logic [7:0] sm3 [7:0]; logic [2:0] wa3, ra3; logic [7:0] rq3, r23;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wa3 <= 0; else begin if (ne2) wa3 <= wa3 + 1; end
  assign ra3 = cfg[5:3];
  always @(posedge clk) if (ne2) begin if (cfg[0]) sm3[wa3][0:0] <= nmq2[0:0]; if (cfg[1]) sm3[wa3][1:1] <= nmq2[1:1]; if (cfg[2]) sm3[wa3][2:2] <= nmq2[2:2]; if (cfg[3]) sm3[wa3][3:3] <= nmq2[3:3]; if (cfg[4]) sm3[wa3][4:4] <= nmq2[4:4]; if (cfg[5]) sm3[wa3][5:5] <= nmq2[5:5]; if (cfg[6]) sm3[wa3][6:6] <= nmq2[6:6]; if (cfg[7]) sm3[wa3][7:7] <= nmq2[7:7]; end always @(posedge clk) if (en2) rq3 <= sm3[ra3];
  always @(posedge clk) r23 <= rq3;
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= nn0;
  assign ov1 = (|s1[1:0]); assign od1 = s1;
  assign ov2 = ne2; always_ff @(posedge clk) od2 <= nmq2;
  assign ov3 = ne2; always_ff @(posedge clk) od3 <= r23;
  assign ov4 = ne2; assign od4 = r23;
endmodule
