module enum_default_values(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  typedef enum logic [2:0] {A = 2, B, C = 6, D} s_t; s_t s; always @(posedge clk) if (rst) s <= A; else case (s) A: s <= B; B: s <= C; C: s <= D; default: s <= A; endcase always @(posedge clk) q <= s;
endmodule

