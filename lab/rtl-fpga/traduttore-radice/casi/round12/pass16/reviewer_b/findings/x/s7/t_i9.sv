module drv(input [3:0] a, output [3:0] o); assign o = a + 1; endmodule
interface ifc; logic [3:0] m [4]; endinterface
module t_i9(input clk, input [2:0] i, input [3:0] d, output logic [3:0] y); logic [3:0] m [4]; always_ff @(posedge clk) m[i][3:2] <= d; assign y = m[1]; endmodule //S clk=0,i=5,d=7;clk=1 //O y //W 0 0
