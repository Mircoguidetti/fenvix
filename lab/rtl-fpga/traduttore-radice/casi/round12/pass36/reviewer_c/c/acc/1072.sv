module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [39:0] in0,
  input logic iv1,
  input logic [23:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [23:0] od1,
  output logic ov2,
  output logic [15:0] od2);
  wire signed [39:0] x0 = in0; logic signed [15:0] y0; wire [4:0] sh0 = cfg[7:3];
  function automatic logic signed [15:0] fs0(input logic signed [39:0] q); if (q > 40'sd32767) return 32767; if (q < -40'sd32768) return -32768; return q; endfunction wire signed [39:0] z0 = (x0 >>> sh0) + $signed({1'b0, sh0 != 0 && x0[sh0 - 1]}); always_comb y0 = fs0(z0);
  typedef enum logic [2:0] {I1=3, L1=5, X1=0, D1=6} st1_t; st1_t cs1, ns1; logic [4:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; unique case (cs1) I1: if (iv0) ns1 = L1; L1: ns1 = en1 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[4:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always @(posedge clk) if (~rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge clk) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [15:0] fd1; always @(posedge clk) if (cs1 inside {I1, L1}) fd1 <= y0; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  typedef enum logic [3:0] {I2=1, L2=2, X2=4, D2=8} st2_t; st2_t cs2, ns2; logic [7:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; case (cs2) I2: if (iv1) ns2 = L2; L2: ns2 = en1 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[7:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always @(posedge clk) if (~rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [23:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= in1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  logic [1:0] pv3; logic [15:0] pd3 [2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv3 <= 0; else begin if (en0) pv3 <= {pv3[0:0], go1}; end always @(posedge clk) if (en0) begin pd3[0] <= fd1; for (int j=1;j<2;j++) pd3[j] <= pd3[j-1]; end
  wire [15:0] nmq3 = pd3[1];
  logic [4:0] lz4; logic [15:0] nn4; wire [15:0] nx4 = fd1[15:0]; always_comb begin lz4 = '0; for (int j=15;j>=0;j--) begin if (nx4[j]) break; lz4 = lz4 + 1; end end assign nn4 = nx4 << lz4 >> cfg[1:0];
  typedef struct packed { logic [2:0] x; logic signed [3:0] y; logic [8:0] z; } t5; t5 [1:0] p5; t5 o5; always_ff @(posedge clk) begin if (go1) p5 <= {p5[0], t5'(nn4)}; o5.x <= p5[1].x + p5[0].y; o5.y <= p5[cfg[0]].y ^ p5[0].x; o5.z <= p5[0].x > p5[1].z ? p5[1].z : -p5[0].y; end
  assign ov0 = iv0; assign od0 = y0;
  assign ov1 = go2; assign od1 = fd2;
  assign ov2 = go1; assign od2 = o5;
endmodule
