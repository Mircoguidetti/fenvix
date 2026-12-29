module sb(input c, input [3:0] d, output reg [3:0] o); always @(posedge c) o = d; endmodule
module sn(input c, input a, output reg o); initial o = 0; always @(posedge c) o <= !o ^ a; endmodule
module sl(input e, input [3:0] d, output reg [3:0] o); always @* if (e) o = d; endmodule
module t(input clk, input [3:0] d, input [1:0] a, b, output wire [3:0] q);
reg [3:0] mm [0:3]; always @(posedge clk) mm[a] = d; wire [3:0] r = mm[b];
reg [1:0] c=0; always @(posedge clk) c <= c + 1; wire en = c[1];
reg [3:0] l [0:1]; always @* if (en) l[1] = r; assign q = l[1];
endmodule
