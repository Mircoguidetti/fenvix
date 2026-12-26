`unconnected_drive pull1
module sub(input en, input [3:0] m, output [4:0] y); assign y = {en, m}; endmodule
`nounconnected_drive
module t(input clk, output [4:0] g); sub u(.y(g)); endmodule
