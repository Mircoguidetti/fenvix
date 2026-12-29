module sb(input c, input [3:0] d, output reg [3:0] o); always @(posedge c) o = d; endmodule
module sn(input c, input a, output reg o); initial o = 0; always @(posedge c) o <= !o ^ a; endmodule
module sl(input e, input [3:0] d, output reg [3:0] o); always @* if (e) o = d; endmodule
module t(input clk, input [3:0] d, input [1:0] a, b, output wire [3:0] q);
reg k2=0; always @(posedge clk) k2 = !k2; reg [3:0] r; always @(posedge k2) r = d;
reg e1=0; always @(posedge clk) e1 <= !e1; wire en = e1 & a[0];
sl i3(en, r, q);
endmodule
