module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
function automatic logic [7:0] f(input logic v, input logic [7:0] x); f = 0; if (v) begin for (int i = 0; i < 8; i++) begin if (!v) return 8'hff; if (x[i]) f = f + 8'(i); end f = f ^ 3; end f = f + 1; endfunction assign y = f(en, a), z = f(e2, b);
endmodule
