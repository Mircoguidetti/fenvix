module t_k1(input signed [3:0] s, output logic y, output bad); always_comb case (s) inside [-2:2]: y = 1; default: y = 0; endcase assign bad = y != (s >= -2 && s <= 2); endmodule
module t_k2(input signed [7:0] t, output logic [1:0] y, output bad); always_comb case (t) inside [$:-10]: y = 0; [-9:25]: y = 1; [26:$]: y = 2; endcase assign bad = y != (t <= -10 ? 0 : t <= 25 ? 1 : 2); endmodule
module t_k3(input int t, output logic y, output bad); always_comb case (t) inside [-5:5]: y = 1; default: y = 0; endcase assign bad = y != (t >= -5 && t <= 5); endmodule
module t_k4(input signed [7:0] t, output logic y, output bad); localparam signed [7:0] LO = -20, HI = 20; always_comb case (t) inside [LO:HI]: y = 1; default: y = 0; endcase assign bad = y != (t >= LO && t <= HI); endmodule
module t_k5(input signed [7:0] t, output logic y, output bad); assign y = t inside {[-20:20]}; assign bad = y != (t >= -20 && t <= 20); endmodule
