//C clk=2
module x8(input clk, input signed [2:0] c, input [2:0] p, output logic [63:0] o0); wire [94:0] a = 95'h3; wire [2:0] q = 4; wire [7:0] v1; assign v1 = 31'(c); assign o0 = {v1, 3'b0} >> 5; endmodule
