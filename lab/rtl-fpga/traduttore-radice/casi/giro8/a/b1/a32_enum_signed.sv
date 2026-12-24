module a32_enum_signed(input clk, input [2:0] d, output reg [15:0] q);
typedef enum logic signed [2:0] { A = -2, B = 1, C } e_t; e_t e; always @(posedge clk) begin e <= e_t'(d); q <= (e == A) ? e : B + e; end
endmodule
