// sc2 init of a var by the outer one with the same name
module t(input [7:0] a, output logic [7:0] g, h); wire [7:0] x = a + 1; if (1) begin : b wire [7:0] x = x + 5; assign g = x; end assign h = a + 6; endmodule
