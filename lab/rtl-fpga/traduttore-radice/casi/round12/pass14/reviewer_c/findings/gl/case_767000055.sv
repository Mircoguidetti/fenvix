module case_767000055(input clk, c, input [7:0] a, b, output [0:0] o);
 logic [39:0] m;
 initial begin m = 0; for (int i = 0; i < 40; i++) if (i % 3 == 0) m[i] <= 1'(i[0]); end
 always_ff @(posedge clk) if (c) m <= {m, a};
 assign o = m[a%40] ^ m[b%40];
endmodule
