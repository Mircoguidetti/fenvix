module m #(parameter logic [3:0] M = 0)(input [3:0] a, output h, output logic g); assign h = a ==? M; always_comb casez (a) M: g = 1; default: g = 0; endcase endmodule
module t(input clk, input [3:0] a, output [2:0] h, g); m #(4'b1??0) x(a,h[0],g[0]); m #(4'b01??) y(a,h[1],g[1]); m #(4'b0?11) z(a,h[2],g[2]); endmodule
