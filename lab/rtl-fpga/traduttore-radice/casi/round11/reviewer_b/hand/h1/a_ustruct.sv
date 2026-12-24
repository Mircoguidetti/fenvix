//C clk=2
module a_ustruct(input clk, input [7:0] i, output reg [7:0] o);
 typedef struct { logic [7:0] a; logic [3:0] b; } t; t r;
 always_ff @(posedge clk) begin r.a <= i; r.b <= i[3:0]; o <= r.a + r.b; end
endmodule
