module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [71:0] in0,
  input logic iv1,
  input logic [31:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [36:0] od0,
  output logic ov1,
  output logic [31:0] od1,
  output logic ov2,
  output logic [31:0] od2);
  logic signed [3:0] a0 [2]; logic signed [3:0] b0 [2]; logic signed [32:0] ac0 [2]; logic signed [36:0] s0;
  for (genvar g=0;g<2;g++) begin : mac0 assign a0[g] = in0[(g*4) % 69 +: 4]; assign b0[g] = cfg[g%8 +: 4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac0[g] <= '0; else begin ac0[g] <= cfg[15] ? '0 : ac0[g] + (a0[g] * b0[g]); end end
  assign s0 = ac0[0] + ac0[1];
  (* ram_style = "block" *) logic [71:0] sm1 [32]; logic [4:0] wa1, ra1; logic [71:0] rq1, r21;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa1 <= 0; end else if (iv0) wa1 <= wa1 + 1; end
  assign ra1 = cfg[7:3];
  always @(posedge clk) begin if (iv0) sm1[wa1] = in0; rq1 <= sm1[ra1]; end
  always @(posedge clk) r21 <= rq1;
  logic tg2; logic [2:0] sy2; logic [31:0] hd2, cq2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (iv1) tg2 <= ~tg2; end always @(posedge clk) if (iv1) hd2 <= in1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  assign ov0 = iv0; assign od0 = s0;
  assign ov1 = (^sy2[2:1]); always_ff @(posedge clk) od1 <= cq2;
  assign ov2 = (^sy2[2:1]); assign od2 = cq2;
endmodule
