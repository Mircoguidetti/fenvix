module t(input clk, input [1:0] a, input [7:0] d, output [31:0] o);
 typedef struct packed {logic [2:0] x; logic [3:0] y;} s; s m [0:3]; always @(posedge clk) m[a].x[2 +: 2] <= d[1:0]; assign o = m[a];
endmodule
