module q8(input logic signed [7:0] a, input logic [3:0] u, output logic signed [15:0] y, z, w, output logic c); assign y=a*u; assign z=a*$signed({1'b0,u}); assign w=a>>>u; assign c=a<u; endmodule
