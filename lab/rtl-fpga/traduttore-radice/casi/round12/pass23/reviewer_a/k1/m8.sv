//# m8
module t(input clk, input [7:0] a, output logic [63:0] o); wire [63:0] v = {8{a}}; assign o = {<<8{v}} ^ {<<{a}} ; endmodule
