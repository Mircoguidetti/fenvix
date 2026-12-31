module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
function automatic logic [7:0] f(input logic e, g, input logic [7:0] a, b, c); f = a; if (e && g) begin f = b; if (g) return c; f = f + 1; end f = f ^ 5; endfunction assign y = f(en, e2, a, b, c); assign z = 0;
endmodule
