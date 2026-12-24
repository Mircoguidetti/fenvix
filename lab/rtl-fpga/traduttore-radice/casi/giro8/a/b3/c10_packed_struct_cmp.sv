module c10_packed_struct_cmp(input clk, input [7:0] a, input [7:0] b, output reg [3:0] q); typedef struct packed signed { logic [3:0] h; logic [3:0] l; } s_t; s_t x, y; assign x = a; assign y = b; always @(posedge clk) q <= {x < y, x == y, x > 0, x >= y};
endmodule
