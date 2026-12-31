// two clocks, one made inside from the other, latches, blocking temp and read across on the same instant
module t(input clk, clk2, rst_n, input [3:0] d, input en, output reg [3:0] a, b, c, e, output [3:0] m, output reg [3:0] f); reg h; always @(posedge clk or negedge rst_n) if (!rst_n) h <= 0; else h <= ~h; wire hc = h; wire gc; reg l; always @* if (!clk2) l = en & h; assign gc = clk2 & l;
 always @(posedge clk) a <= d; always @(posedge hc) b <= a; always @(negedge hc) c <= b + a; always @(posedge gc or negedge rst_n) if (!rst_n) e <= 0; else e <= e + c; reg [3:0] lt; always_latch if (gc) lt = a; assign m = lt ^ e; reg [3:0] tmp; always @(posedge clk2) begin tmp = a + b; f <= tmp ^ {4{h}}; end endmodule
//CLK=clk=2,clk2=6@1
