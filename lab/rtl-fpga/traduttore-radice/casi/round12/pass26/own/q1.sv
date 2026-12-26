//C clk=2
module q1(input clk, input z, output logic [63:0] y); wire [94:0] a = 95'h400000000000000000000000; wire signed [31:0] b = 32'hffffffff; wire [4:0] c = 5'h1f; assign y = !(c[3 +: 2] ? (a[3 -: 33] + b[10:1]) : 64'h1); endmodule
