module sb(input c, input [3:0] d, output reg [3:0] o); always @(posedge c) o = d; endmodule
module sn(input c, input a, output reg o); initial o = 0; always @(posedge c) o <= !o ^ a; endmodule
module sl(input e, input [3:0] d, output reg [3:0] o); always @* if (e) o = d; endmodule
module t(input clk, input [3:0] d, input [1:0] a, b, output reg [3:0] q);
reg [3:0] r; always @(posedge clk or posedge a[1]) if (a[1]) r = 0; else r = d;
reg e1=0; always @(posedge clk) e1 <= !e1; wire en = e1 & a[0];
always @(posedge en) q = r;
endmodule
