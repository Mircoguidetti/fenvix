module s3(input [63:0] a, output [63:0] y); wire [6:0] c = 7'h0; wire [7:0] b=8'h49; assign y = ((a >= 0) - (4'h0 % 4'h0)); endmodule
