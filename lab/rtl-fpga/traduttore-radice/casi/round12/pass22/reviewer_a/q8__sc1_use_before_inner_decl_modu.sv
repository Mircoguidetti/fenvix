// sc1 use before inner decl: module wire, always block
module t(input [7:0] a, output logic [7:0] g, h); logic [7:0] x; assign x = a + 1; always_comb begin logic [7:0] y; y = x; begin logic [7:0] z; z = x; begin logic [7:0] x; x = 5; g = y + z + x; end end end assign h = a + a + 7; endmodule
