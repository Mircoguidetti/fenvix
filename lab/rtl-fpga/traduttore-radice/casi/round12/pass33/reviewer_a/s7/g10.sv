module s #(parameter D=1)(input clk, input logic e = D, output logic [3:0] n); always_ff @(posedge clk) if (e) n <= n+1; endmodule
module t(input clk, input a, output [3:0] y, z); logic r; always_ff @(posedge clk) r <= a; s #(1) u(clk, r, y); s #(0) v(clk, r, z); endmodule
