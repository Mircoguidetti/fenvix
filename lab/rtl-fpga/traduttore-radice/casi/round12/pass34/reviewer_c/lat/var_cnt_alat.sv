module sb(input c, input [3:0] d, output reg [3:0] o); always @(posedge c) o = d; endmodule
module sn(input c, input a, output reg o); initial o = 0; always @(posedge c) o <= !o ^ a; endmodule
module sl(input e, input [3:0] d, output reg [3:0] o); always @* if (e) o = d; endmodule
module t(input clk, input [3:0] d, input [1:0] a, b, output reg [3:0] q);
reg [7:0] p; always @(posedge clk) p[b +: 4] = d; wire [3:0] r = p[3:0];
reg [1:0] c=0; always @(posedge clk) c <= c + 1; wire en = c[1];
always_latch if (en) q <= r;
endmodule
