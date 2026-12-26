module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule



module z4(input clk, input [15:0] a, output [15:0] o); logic [-1:2][3:0] v; always_ff @(posedge clk) begin v[-1] <= a; v[0:1] <= {v[1], a[7:4]}; v[2][a[1:0]] <= v[-1][3]; end assign o = v; endmodule
















