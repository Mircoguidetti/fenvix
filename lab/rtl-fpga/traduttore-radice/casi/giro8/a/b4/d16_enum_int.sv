module d16_enum_int(input clk, input [1:0] a, output reg [7:0] q); typedef enum {A, B = 5, C, D = -1} e; e s; always @(posedge clk) begin case (s) A: s <= a[0] ? B : C; B: s <= C; C: s <= D; default: s <= A; endcase q <= s; end
endmodule
