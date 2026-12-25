module wi_star_twice(input clk, input [7:0] a, b, output logic [7:0] y, z); logic [7:0] x; wire [7:0] w = ~x; always @* begin x = a; y = w ^ b; x = b; end assign z = x; endmodule
