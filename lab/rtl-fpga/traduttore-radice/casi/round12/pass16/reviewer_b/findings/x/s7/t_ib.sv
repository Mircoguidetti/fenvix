module drv(input [3:0] a, output [3:0] o); assign o = a + 1; endmodule
interface ifc; logic [3:0] m [4]; endinterface
module t_ib(input clk, input [3:0] i, input [3:0] d, output logic [15:0] y); always_ff @(posedge clk) y[{i, 2'b00} +: 4] <= d; endmodule //S clk=0,i=5,d=7;clk=1 //O y //W 0 0
