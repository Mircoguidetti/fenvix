module f2c(input clk, input signed [1:0][7:0] v, output [23:0] y, output lt); assign y = v[1:0]; assign lt = v[1:0] < 0; endmodule
