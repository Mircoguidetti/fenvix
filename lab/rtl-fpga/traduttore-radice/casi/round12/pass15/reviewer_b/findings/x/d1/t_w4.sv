module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w4(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; task automatic s(output logic [7:0] x); x = d; endtask always @(posedge clk) begin s(m[p+1]); o <= m[p]; end endmodule
