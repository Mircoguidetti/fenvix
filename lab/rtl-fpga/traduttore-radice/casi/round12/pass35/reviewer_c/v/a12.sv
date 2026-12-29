module c #(parameter D=4)(input clk, input [3:0] a, input [$clog2(D)-1:0] i, output logic [3:0] y); logic [3:0] m[D]; always_ff @(posedge clk) begin m[i] <= a; y <= m[D-1]; end endmodule
module t(input clk, input [3:0] a, input [2:0] i, output [3:0] y, z, w); c #(3) x(clk, a, i[1:0], y); c #(8) v(clk, a, i, z); c #(5) u(clk, a, i, w); endmodule
