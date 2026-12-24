// blocking-assigned clocks and resets, several shapes
module c1(input clk, input rst_n, input [7:0] d, output reg [7:0] q, output reg [7:0] s);
  reg ck2; reg [2:0] n;
  always @(posedge clk or negedge rst_n) if (!rst_n) begin n = 0; ck2 = 0; end else begin n = n + 1; if (n == 3) begin n = 0; ck2 = ~ck2; end end
  always @(posedge clk) q <= d;
  always @(posedge ck2 or negedge rst_n) if (!rst_n) s <= 0; else s <= s + q;
endmodule
module c2(input clk, input a, input [3:0] d, output reg [3:0] q);
  reg r; always @(posedge clk) r = a;
  always @(posedge clk or posedge r) if (r) q <= 0; else q <= q + d;
endmodule
module c3(input clk, input a, input [3:0] d, output reg [3:0] q, output reg [3:0] p);
  reg r; always @(negedge clk) r = a; wire g = clk & r;
  always @(posedge g) q <= d; always @(posedge clk) p <= q;
endmodule
module c4(input clk, input [3:0] d, output reg [3:0] q, output reg [3:0] p, output reg e);
  // blocking one-shot flag used as a strobe clock
  always @(posedge clk) begin p <= p + 1; e = (p[1:0] == 2); end
  always @(posedge e) q <= p;
endmodule
module c5(input clk, input rst, input rx, output reg [7:0] data, output reg valid);
  // UART receiver with a baud tick made by a blocking counter
  reg [1:0] cnt; reg tick; reg [2:0] n;
  always @(posedge clk) if (rst) begin cnt = 0; tick = 0; end else begin cnt = cnt + 1; tick = (cnt == 0); end
  reg rxs; always @(posedge clk) rxs <= rx;
  always @(posedge tick or posedge rst) if (rst) begin n <= 0; valid <= 0; data <= 0; end else begin data <= {rxs, data[7:1]}; n <= n + 1; valid <= &n; end
endmodule
module c6(input clk, input [3:0] d, output reg [3:0] q, output reg [3:0] p);
  wire c = clk; wire cd = c; always @(posedge clk) q <= d; always @(posedge cd) p <= q;
endmodule
module c7(input clk, input [3:0] d, output reg [3:0] q, output reg [3:0] p);
  reg cd; always @(clk) cd = clk; always @(posedge clk) q <= d; always @(posedge cd) p <= q;
endmodule
module c8(input clk, input [3:0] d, output reg [3:0] q, output reg [3:0] p);
  reg cd; always @(clk) cd <= clk; always @(posedge clk) q <= d; always @(posedge cd) p <= q;
endmodule
module c9(input clk, input [3:0] d, output reg [3:0] q, output reg [3:0] p);
  reg cd; always @(posedge clk or negedge clk) cd = clk; always @(posedge clk) q <= d; always @(posedge cd) p <= q;
endmodule
module c10(input clk, input [3:0] d, output reg [3:0] q, output reg [3:0] p, output reg [3:0] z);
  reg [1:0] k; always @(posedge clk) begin k <= k + 1; z <= d; end
  reg w; always @* w = k[1]; always @(posedge w) begin q = z; p <= q; end
endmodule
module c11(input clk, input rst_n, input [3:0] d, output reg [3:0] q, output reg f);
  always @(posedge clk or negedge rst_n) if (!rst_n) f = 0; else f = &d[1:0];
  always @(posedge f or negedge rst_n) if (!rst_n) q <= 0; else q <= q + 1;
endmodule
module c12(input clk, input [3:0] d, output reg [3:0] q);
  reg [3:0] a; reg div = 0; always @(posedge clk) begin a <= d; div = !div; end
  always @(negedge div) q <= a;
endmodule
module c13(input clk, input [1:0] sel, input [3:0] d, output reg [3:0] q, output reg [3:0] p);
  reg [2:0] n; always @(posedge clk) n = n + 1; wire m = sel[0] ? n[0] : clk;
  always @(posedge clk) q <= d; always @(posedge m) p <= q;
endmodule
