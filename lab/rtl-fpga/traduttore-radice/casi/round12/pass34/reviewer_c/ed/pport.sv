module pe(input [1:0] c, output reg [7:0] o); initial o=0; always @(posedge c) o <= o + 1; endmodule
module t(input clk, input [3:0] a, b, input en, output [7:0] q, output [7:0] w);
wire [1:0] z = b; pe u(z, q);
endmodule
