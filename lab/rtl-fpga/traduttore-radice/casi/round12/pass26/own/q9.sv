//C clk=2
module q9(input clk, input z, output logic [63:0] y); wire [94:0] a = 95'h400000000000000000000000; wire signed [31:0] b = 32'hffffffff; wire [4:0] c = 5'h1f; assign y = {4'((2 ** 0)), c[3:2]}; endmodule
