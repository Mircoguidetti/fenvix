module d26_inline_struct_wire(input clk, input [7:0] a, output reg [7:0] q); typedef struct packed { logic [2:0] op; logic signed [4:0] im; } s_t; s_t s; always_comb begin s = a; s.op = s.op + 1; end always_ff @(posedge clk) q <= {s.im, s.op};
endmodule
