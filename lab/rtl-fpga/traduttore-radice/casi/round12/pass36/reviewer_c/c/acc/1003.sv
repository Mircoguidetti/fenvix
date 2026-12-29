module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [15:0] in0,
  input logic iv1,
  input logic signed [71:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [2:0] od1);
  wire signed [71:0] x0 = in1; logic signed [15:0] y0; wire [4:0] sh0 = cfg[7:3];
  function automatic logic signed [15:0] fs0(input logic signed [71:0] q); if (q > 72'sd32767) return 32767; if (q < -72'sd32768) return -32768; return q; endfunction wire signed [71:0] z0 = (x0 + (sh0 == 0 ? 0 : (72'sd1 <<< (sh0 - 1)))) >>> sh0; always_comb y0 = fs0(z0);
  logic tg1; logic [2:0] sy1; logic [71:0] hd1, cq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if (iv1) tg1 <= ~tg1; end always @(posedge clk) if (iv1) hd1 <= in1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge clk) if (^sy1[2:1]) cq1 <= hd1;
  logic [2:0] mk2; wire [2:0] rq2x = cq1[2:0]; wire [2:0] hi2 = rq2x & mk2; wire [2:0] pk2 = |hi2 ? hi2 : rq2x; logic [2:0] gt2; always_comb begin gt2 = '0; for (int j=2;j>=0;j--) if (pk2[j]) gt2 = 3'(1) << j; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk2 <= '1; else begin if ((^sy1[2:1]) & |gt2) mk2 <= ~(gt2 | (gt2 - 1)); end
  assign ov0 = iv1; assign od0 = y0;
  assign ov1 = (|gt2); assign od1 = gt2;
endmodule
