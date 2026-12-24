//C -
module c_int1(input [7:0] a, input [7:0] b, input [4:0] n, output [31:0] y); wire [31:0] t = ~{31'd0, a != b}; assign y = ~{31'd0, a != b} >> n; endmodule
