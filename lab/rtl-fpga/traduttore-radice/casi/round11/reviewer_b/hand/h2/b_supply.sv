//C clk=2
module b_supply(input a, input en, output y, output z, output [1:0] w); supply1 vdd; supply0 gnd; assign y = a & vdd | gnd; wire n; pullup (n); bufif0 (n, a, en); assign z = n; assign (strong1, weak0) w[0] = a; assign (weak1, weak0) w[1] = 1; assign w[1] = en ? a : 1'bz; endmodule
