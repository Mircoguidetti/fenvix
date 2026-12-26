







module q9(input signed [7:0] a, input signed [3:0] b, output logic [7:0] r); struct packed {logic signed [3:0] x; logic signed [7:0] y;} s; assign s.x = 0; assign s.y = a ** b; assign r = s.y; endmodule







