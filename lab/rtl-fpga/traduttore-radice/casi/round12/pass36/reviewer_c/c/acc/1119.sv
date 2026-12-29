module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [3:0] in0,
  input logic iv1,
  input logic signed [7:0] in1,
  input logic iv2,
  input logic [3:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [3:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [19:0] od2,
  output logic ov3,
  output logic [19:0] od3);
  (* ram_style = "block" *) logic [3:0] sm0 [32]; logic [4:0] wa0, ra0; logic [3:0] rq0, r20;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wa0 <= 0; else begin if (iv0) wa0 <= wa0 + 1; end
  assign ra0 = cfg[7:3];
  always @(posedge clk) begin if (iv0) sm0[wa0] <= in0; if (en2) rq0 <= sm0[ra0]; end
  always @(posedge clk) r20 <= rq0;
  logic [7:0] a1 [4]; logic signed [7:0] b1 [4]; logic [15:0] ac1 [4]; logic signed [19:0] s1;
  for (genvar g=0;g<4;g++) begin : mac1 assign a1[g] = in1[(g*8) % 1 +: 8]; assign b1[g] = cfg[g%8 +: 8]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac1[g] <= '0; else begin ac1[g] <= cfg[15] ? '0 : ac1[g] + (cfg[4] ? a1[g] * b1[g] : a1[g] - b1[g]); end end
  assign s1 = ac1[0] + ac1[1] + ac1[2] + ac1[3];
  logic tg2; logic [2:0] sy2; logic [3:0] hd2, cq2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (iv2) tg2 <= ~tg2; end always @(posedge clk) if (iv2) hd2 <= in2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  logic [2:0] pv4; logic [2:0][19:0] pd4; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv4 <= 0; end else if (en0) pv4 <= pv4 << 1 | (|s1[1:0]); end always @(posedge clk) if (en0) pd4 <= {pd4[1:0], 20'(s1)};
  wire [19:0] nmq4 = pd4[2];
  assign ov0 = iv0; assign od0 = r20;
  assign ov1 = (^sy2[2:1]); assign od1 = cq2;
  assign ov2 = pv4[2]; always_ff @(posedge clk) od2 <= nmq4;
  assign ov3 = pv4[2]; assign od3 = nmq4;
endmodule
