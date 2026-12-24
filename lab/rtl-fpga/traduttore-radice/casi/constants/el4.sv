module el4(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
typedef enum logic [2:0] {A = 1, B = 5, C} t; localparam t D = B; localparam E = C; always @(posedge clk) q <= {D, E} + d;
endmodule
