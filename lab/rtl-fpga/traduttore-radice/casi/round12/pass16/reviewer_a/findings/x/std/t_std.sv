module sx(input [7:0] x, output [7:0] y); assign y = x; endmodule
module so(input [3:0] x, output signed [3:0] y); assign y = x; endmodule
module t_std(input clk, input [7:0] a, output [31:0] o, output logic [7:0] m1, output reg [7:0] m2);
