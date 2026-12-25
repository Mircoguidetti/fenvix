module rf_supply(input clk, input a, output q, r); supply0 g; supply1 v; assign q = a ? g : v; assign r = v & a; endmodule
