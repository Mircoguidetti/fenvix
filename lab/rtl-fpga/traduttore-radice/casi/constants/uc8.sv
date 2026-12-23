module uc8(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
struct packed { logic [(('1 > 3) ? 3 : 1):0] h; logic [2:0] l; } s; always @(posedge clk) begin s <= d; q <= {s.h, 1'b1, s.l}; end
endmodule
