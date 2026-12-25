module drv(input [3:0] a, output [3:0] o); assign o = a + 1; endmodule
interface ifc; logic [3:0] m [4]; endinterface
module t_ie(input clk, input [2:0] i, input [3:0] d, output logic [3:0] y); logic [1:0][3:0] m [2]; always_ff @(posedge clk) m[i[0]][i[2:1]] <= d; assign y = m[0][0]; endmodule //S clk=0,i=4,d=7;clk=1 //O y //W 0 0
