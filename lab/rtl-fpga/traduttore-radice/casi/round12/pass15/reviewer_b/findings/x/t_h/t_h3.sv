module t_h3(input clk, input a, output y); assign y = (a === 1'bx) ? 1'b1 : a; endmodule //SIM a=0;a=1 -> y
