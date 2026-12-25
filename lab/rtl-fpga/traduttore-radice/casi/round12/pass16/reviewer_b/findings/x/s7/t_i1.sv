module drv(input [3:0] a, output [3:0] o); assign o = a + 1; endmodule
module t_i1(input clk, input [2:0] i, input [3:0] d, output [3:0] y); logic [3:0] m [4]; task automatic wr(input [2:0] k, input [3:0] v); m[k] <= v; endtask always_ff @(posedge clk) wr(i, d); assign y = m[1]; endmodule //S clk=0,i=5,d=7;clk=1 //O y //W 0 0
