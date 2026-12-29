module q10(input logic [3:0] a, input logic signed [3:0] b, output logic [7:0] y, z, output logic signed [7:0] w); assign y=a+b; assign z=$signed(a)+b; assign w= b>=0 ? b : -b; endmodule
