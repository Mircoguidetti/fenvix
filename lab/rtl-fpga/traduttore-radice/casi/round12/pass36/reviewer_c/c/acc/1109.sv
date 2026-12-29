module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [7:0] in0,
  input logic iv1,
  input logic [15:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [51:0] od2,
  output logic ov3,
  output logic [51:0] od3);
  logic [3:0] lz0; logic [7:0] nn0; wire [7:0] nx0 = in0[7:0]; always_comb begin lz0 = 8; for (int j=0;j<8;j++) if (nx0[j]) lz0 = 7-j; end assign nn0 = nx0 << lz0 >> cfg[1:0];
  logic tg1; logic [2:0] sy1; logic [7:0] hd1, cq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if (iv0) tg1 <= ~tg1; end always @(posedge clk) if (iv0) hd1 <= nn0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge clk) if (^sy1[2:1]) cq1 <= hd1;
  logic signed [7:0] a2 [3]; logic signed [7:0] b2 [3]; logic signed [47:0] ac2 [3]; logic signed [51:0] s2;
  for (genvar g=0;g<3;g++) begin : mac2 assign a2[g] = cq1[(g*8) % 1 +: 8]; assign b2[g] = cfg[g%8 +: 8]; always @(posedge clk) if (~rst_n) ac2[g] <= 0; else begin ac2[g] <= cfg[15] ? '0 : ac2[g] - (48'(a2[g]) * b2[g]); end end
  always @* begin : acc2 integer j; s2 = ac2[0]; for (j=1;j<3;j=j+1) s2 = s2 + $signed(ac2[j]); end
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= nn0;
  assign ov1 = (^sy1[2:1]); assign od1 = cq1;
  assign ov2 = (^sy1[2:1]); assign od2 = s2;
  assign ov3 = (^sy1[2:1]); always_ff @(posedge clk) od3 <= s2;
endmodule
