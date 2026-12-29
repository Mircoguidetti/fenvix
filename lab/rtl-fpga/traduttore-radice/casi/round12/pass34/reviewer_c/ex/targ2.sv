module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
task automatic tk(input [3:0] z, output [7:0] o); if (z[0]) o = z; endtask always @(posedge clk) tk(a,q); assign w=q;
endmodule
