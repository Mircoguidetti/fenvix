module pe1(input c, output reg [7:0] o); initial o=0; always @(posedge c) o <= o + 1; endmodule
module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
pe1 u(a[2:1], w);
endmodule
