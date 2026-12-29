module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
task tk(input [3:0] z, output [7:0] o); reg [7:0] c; begin c = c + z; o = c; end endtask reg [7:0] p; always @(posedge clk) tk(a,q); assign w=q;
endmodule
