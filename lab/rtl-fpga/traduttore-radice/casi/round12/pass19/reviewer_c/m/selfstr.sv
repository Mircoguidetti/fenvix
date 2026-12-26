module t(input clk, input [7:0] a, output reg [15:0] q);
typedef struct {logic [7:0] x, y;} s_t; s_t s;
always @(posedge clk) begin s = '{s.y, a}; s = '{x: s.y, y: s.x}; q <= {s.x, s.y}; end
endmodule
