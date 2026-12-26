module c #(parameter M = "SLOW")(output [2:0] y); assign y = {M == "FAST", M == "F", M == "SLOW"}; endmodule
module t_str(input clk, input a, output [8:0] o); c u0(o[2:0]); c #("FAST") u1(o[5:3]); c #("F") u2(o[8:6]); endmodule
