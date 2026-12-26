module t(input clk, input [7:0] a, output reg [7:0] q);
typedef enum logic [1:0] {A, B, C} st; st s;
always @(posedge clk) begin case (s) A: s <= B; B: s <= C; default: s <= st'(a[1:0]); endcase q <= s; end
endmodule
