module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
function automatic logic [7:0] f(input logic x, w, input logic [7:0] a, b, c); f = a; if (x && w) return c; if (x) begin f = b; if (w) return a; f = f + 1; end f = f ^ 5; endfunction assign y = f(en, e2, a, b, c), z = f(s[0], s[1], c, a, b);
endmodule
