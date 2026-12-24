module d28_struct_ff_whole(input clk, input [7:0] a, output reg [7:0] q); typedef struct packed { logic [2:0] op; logic [4:0] im; } s_t; s_t s; always_ff @(posedge clk) begin s <= a; q <= s; end
endmodule
