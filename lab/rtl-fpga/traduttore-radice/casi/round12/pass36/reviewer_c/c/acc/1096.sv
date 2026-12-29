module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [39:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [19:0] od0,
  output logic ov1,
  output logic [51:0] od1,
  output logic ov2,
  output logic [51:0] od2,
  output logic ov3,
  output logic [51:0] od3);
  logic [7:0] a0 [8]; logic signed [7:0] b0 [8]; logic [15:0] ac0 [8]; logic signed [19:0] s0;
  for (genvar g=0;g<8;g++) begin : mac0 assign a0[g] = in0[(g*8) % 33 +: 8]; assign b0[g] = cfg[g%8 +: 8]; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) ac0[g] <= 0; else begin if (iv0) ac0[g] <= cfg[15] ? '0 : ac0[g] - ($signed(a0[g]) * $signed({1'b0, b0[g]})); end end
  always_comb begin s0 = '0; for (int j=0;j<8;j++) s0 += ac0[j]; end
  logic [7:0] a1 [4]; logic [7:0] b1 [4]; logic [47:0] ac1 [4]; logic signed [51:0] s1;
  for (genvar g=0;g<4;g++) begin : mac1 assign a1[g] = in0[(g*8) % 33 +: 8]; assign b1[g] = cfg[g%8 +: 8]; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) ac1[g] <= '1; else begin if (iv0 & en2) ac1[g] <= cfg[15] ? '0 : ac1[g] + ((a1[g] * b1[g]) >>> cfg[2:0]); end end
  assign s1 = ac1[0] + ac1[1] + ac1[2] + ac1[3];
  logic tg2; logic [2:0] sy2; logic [51:0] hd2, cq2; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (iv0) tg2 <= ~tg2; end always @(posedge ckb) if (iv0) hd2 <= s1; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge ckb) if (^sy2[2:1]) cq2 <= hd2;
  wire signed [51:0] x3 = s1; logic signed [15:0] y3; wire [3:0] sh3 = cfg[7:3];
  function automatic logic signed [15:0] fs3(input logic signed [51:0] q); if (q > 52'sd32767) return 32767; if (q < -52'sd32768) return -32768; return q; endfunction wire signed [51:0] z3 = x3 >>> sh3; always_comb y3 = fs3(z3);
  typedef struct packed { logic signed [8:0] x; logic signed [35:0] y; logic [6:0] z; } t4; t4 [1:0] p4; t4 o4; always_ff @(posedge ckb) begin if (iv0) p4 <= {p4[0], t4'(s1)}; o4.x <= p4[1].x + p4[0].y; o4.y <= p4[cfg[0]].y >>> p4[0].x; o4.z <= p4[0].x > p4[1].z ? p4[1].z : -p4[0].y; end
  assign ov0 = (|s0[1:0]); assign od0 = s0;
  assign ov1 = iv0; always_ff @(posedge ckb) od1 <= s1;
  assign ov2 = iv0; assign od2 = o4;
  assign ov3 = iv0; always_ff @(posedge ckb) od3 <= o4;
endmodule
