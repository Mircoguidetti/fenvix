module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
function automatic logic [7:0] f(input logic e, g, input logic [7:0] a, b); if (e) begin if (g) return a; end return b; endfunction assign y = f(en, e2, a, b), z = f(e2, en, b, c);
endmodule
