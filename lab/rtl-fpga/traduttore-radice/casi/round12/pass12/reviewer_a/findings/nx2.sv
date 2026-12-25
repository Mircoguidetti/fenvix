module nx2(input clk, input [7:0] a, b, input c, output logic [7:0] y, z);
 logic [7:0] n; wire [7:0] u = n + 1;
 always_comb begin n = a; if (c) y = u; else y = b; n = n + 2; end
 logic [7:0] p[2]; wire [7:0] v = p[0] ^ p[1];
 always_comb begin p[0] = a; p[1] = b; z = v; p[1] = a & b; end
endmodule
