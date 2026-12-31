module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
function automatic logic [7:0] g(input logic [3:0] op, input logic [7:0] x, k); g = x; if (op[0]) begin g = x + k; if (!op[0]) return x; g = g ^ 8'h55; end g = g + 1; endfunction assign y = g(s, a, b), z = c;
endmodule
