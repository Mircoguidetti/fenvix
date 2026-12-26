// ==ty1
module t(input clk, input [7:0] a, output reg [7:0] q);
typedef enum logic [1:0] {A, B, C} st; st s;
always @(posedge clk) begin case (s) A: s <= B; B: s <= C; default: s <= st'(a[1:0]); endcase q <= s; end
endmodule
// ==blk_ff
module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [4]; int p;
always @(posedge clk) begin p = 0; foreach (v[i]) if (v[i] < v[p]) p = i; v[p] <= a; q <= v[p]; end
endmodule
// ==selfpk
module t(input clk, input [7:0] a, output reg [31:0] q);
logic [3:0][7:0] v; always @(posedge clk) begin v = {v[2:0], a}; v[0] = v[3]; q <= v; end
endmodule
// ==self2d
module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [2][2];
always @(posedge clk) begin v[0] = '{a, v[1][0]}; v[1] = v[0]; v = '{v[1], v[0]}; q <= v[1][1]; end
endmodule
// ==selfstr
module t(input clk, input [7:0] a, output reg [15:0] q);
typedef struct {logic [7:0] x, y;} s_t; s_t s;
always @(posedge clk) begin s = '{s.y, a}; s = '{x: s.y, y: s.x}; q <= {s.x, s.y}; end
endmodule
// ==selffunc
module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [0:2];
function automatic logic [7:0] g(input logic [7:0] w [0:2]); g = w[0] + w[1]; endfunction
always @(posedge clk) begin v = '{a, g(v), v[2]}; q <= v[1]; end
endmodule
// ==selfcomb
module t(input [7:0] a, b, c, input s, output [23:0] q);
logic [7:0] v [0:2];
always_comb begin v[0] = a; v[1] = b; v[2] = c; if (s) v = '{v[1], v[2], v[0]}; end
assign q = {v[0], v[1], v[2]};
endmodule
// ==selfcond
module t(input [7:0] a, b, c, input s, output [23:0] q);
logic [7:0] v [0:2], w [0:2];
always_comb begin v[0] = a; v[1] = b; v[2] = c; w = v; w[0:1] = w[1:2]; v[1:2] = s ? v[0:1] : w[0:1]; end
assign q = {v[0], v[1], v[2]};
endmodule
// ==selfif
module t(input [7:0] a, b, c, input s, output [23:0] q);
logic [7:0] v [0:2]; wire [7:0] k = v[0] ^ c;
always @(a, b, s) begin v = '{a, b, a}; if (s) v = '{v[2], v[0], k}; end
assign q = {v[0], v[1], v[2]};
endmodule
