module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
task tk(input [3:0] z); q = q + z; endtask always @(posedge clk) if (en) tk(a); else tk(b); assign w=q;
endmodule
