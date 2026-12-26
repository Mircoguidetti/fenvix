`unconnected_drive pull1
module sub(input i, output o); assign o=i; endmodule
`nounconnected_drive
module t(input clk, input a,b, output y); sub s(.i(),.o(y)); endmodule
