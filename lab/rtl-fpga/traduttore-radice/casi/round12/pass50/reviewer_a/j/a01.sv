module t(input clk, input en, input [7:0] a, b, output logic [7:0] y, z);
 function automatic logic [7:0] sat(input logic [7:0] x, y, input logic en); logic [8:0] s; s = x + y; if (!en) return x; if (s[8]) begin if (en) return 8'hff; else return 0; end else if (x > y) return s[7:0]; else begin if (x > y) return 1; return s[7:0] ^ 1; end endfunction
 always_comb y = sat(a,b,en); always_ff @(posedge clk) z <= sat(b,a,en);
endmodule
