module r10_wire_multi_decl(input clk, input [3:0] a, b, output reg [4:0] q); wire [3:0] x = a & b, y = x ^ a, z; wire c; assign {c, z} = x + y; always @(posedge clk) q <= {c, z}; endmodule
