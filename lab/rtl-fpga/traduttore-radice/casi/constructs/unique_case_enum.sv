module unique_case_enum(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  typedef enum logic [1:0] {A, B, C} s_t; s_t s; always @(posedge clk) begin if (rst) s <= A; else unique case (s) A: s <= B; B: s <= C; C: s <= A; endcase q <= s; end
endmodule
