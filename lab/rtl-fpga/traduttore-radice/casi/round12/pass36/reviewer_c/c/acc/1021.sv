module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [127:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [127:0] od0,
  output logic ov1,
  output logic [127:0] od1,
  output logic ov2,
  output logic [127:0] od2,
  output logic ov3,
  output logic [127:0] od3,
  output logic ov4,
  output logic [127:0] od4,
  output logic ov5,
  output logic [127:0] od5);
  typedef struct packed { logic [55:0] x; logic signed [52:0] y; logic signed [18:0] z; } t0; t0 [1:0] p0; t0 o0; always_ff @(posedge clk) begin if (iv0) p0 <= {p0[0], t0'(in0)}; o0.x <= p0[1].x + p0[0].y; o0.y <= p0[cfg[0]].y * p0[0].x; o0.z <= p0[0].x > p0[1].z ? p0[1].z : -p0[0].y; end
  logic [3:0] pv1; logic [127:0] pd1 [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv1 <= 0; else begin if (en0) pv1 <= {pv1[2:0], iv0}; end always @(posedge clk) if (en0) begin pd1[0] <= o0; for (int j=1;j<4;j++) pd1[j] <= pd1[j-1]; end
  wire [127:0] nmq1 = pd1[3];
  typedef enum logic [3:0] {I2=1, L2=2, X2=4, D2=8} st2_t; st2_t cs2, ns2; logic [3:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; case (cs2) I2: if (pv1[3]) ns2 = L2; L2: ns2 = en0 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[3:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always @(posedge clk) if (~rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [127:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= nmq1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  typedef enum logic [3:0] {I3=1, L3=2, X3=4, D3=8} st3_t; st3_t cs3, ns3; logic [3:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; unique case (cs3) I3: if (pv1[3]) ns3 = L3; L3: ns3 = en0 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[3:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always @(posedge clk) if (~rst_n) cs3 <= I3; else begin cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [127:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= nmq1; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  wire signed [127:0] x4 = fd3; logic signed [3:0] y4; wire [4:0] sh4 = cfg[7:3];
  wire signed [127:0] z4 = (x4 + (sh4 == 0 ? 0 : (128'sd1 <<< (sh4 - 1)))) >>> sh4; assign y4 = (&z4[127:3] | ~|z4[127:3]) ? z4[3:0] : {z4[127], {3{~z4[127]}}};
  (* ram_style = "block" *) logic [127:0] sm5 [7:0]; logic [2:0] wa5, ra5; logic [127:0] rq5, r25;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wa5 <= 0; else begin if (go3) wa5 <= wa5 + 1; end
  assign ra5 = cfg[5:3] ^ wa5;
  always @(posedge clk) begin if (go3) begin if (cfg[0]) sm5[wa5][15:0] <= fd3[15:0]; if (cfg[1]) sm5[wa5][31:16] <= fd3[31:16]; if (cfg[2]) sm5[wa5][47:32] <= fd3[47:32]; if (cfg[3]) sm5[wa5][63:48] <= fd3[63:48]; if (cfg[4]) sm5[wa5][79:64] <= fd3[79:64]; if (cfg[5]) sm5[wa5][95:80] <= fd3[95:80]; if (cfg[6]) sm5[wa5][111:96] <= fd3[111:96]; if (cfg[7]) sm5[wa5][127:112] <= fd3[127:112]; end if (en0) rq5 <= sm5[ra5]; end
  always @(posedge clk) r25 <= rq5;
  logic [3:0] pv6; logic [127:0] pd6 [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv6 <= 0; else begin if (en1) pv6 <= {pv6[2:0], go3}; end always @(posedge clk) if (en1) begin pd6[0] <= fd3; for (int j=1;j<4;j++) pd6[j] <= pd6[j-1]; end
  wire [127:0] nmq6 = pd6[3];
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= o0;
  assign ov1 = pv1[3]; always_ff @(posedge clk) od1 <= nmq1;
  assign ov2 = go2; assign od2 = fd2;
  assign ov3 = go3; assign od3 = fd3;
  assign ov4 = pv6[3]; assign od4 = nmq6;
  assign ov5 = pv6[3]; assign od5 = nmq6;
endmodule
