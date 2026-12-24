module a31_struct_signed(input clk, input [7:0] d, output reg [15:0] q);
typedef struct packed { logic signed [3:0] a; logic [3:0] b; } s_t; s_t s; assign s = d;
always @(posedge clk) q <= s.a + 16'sd0 + $signed(s.b);
endmodule
