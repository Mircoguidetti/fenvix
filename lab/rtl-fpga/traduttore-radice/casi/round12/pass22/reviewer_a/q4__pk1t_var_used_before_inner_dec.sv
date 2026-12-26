// pk1t var used before inner decl
module t(input [7:0] a, output logic [7:0] g, h); wire [7:0] x = a + 1; if (1) begin : b wire [7:0] y = x; wire [7:0] x = a + 5; assign g = y + x; end assign h = a + a + 6; endmodule
