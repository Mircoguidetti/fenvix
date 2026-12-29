typedef struct packed {logic [3:0] a; logic v;} st; module s(input clk, input st e = '{4'd5, 1'b1}, output logic [3:0] q); always_ff @(posedge clk) if (e.v) q <= e.a; endmodule
module t(input clk, input [4:0] a, output [3:0] y); st w; always_ff @(posedge clk) w <= a; s u(clk, w, y); endmodule
