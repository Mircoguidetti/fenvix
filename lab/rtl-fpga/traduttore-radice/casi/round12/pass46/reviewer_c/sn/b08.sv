module b08(input clk, input [3:0] s, input [15:0][3:0] d, output logic [3:0] y); // mux by an or of ands with replicate, and a generate tree
logic [3:0] t [31]; for (genvar i = 0; i < 16; i++) assign t[15+i] = d[i]; for (genvar l = 0; l < 4; l++) for (genvar i = 0; i < (1 << l); i++) assign t[(1<<l)-1+i] = s[3-l] ? t[(2<<l)-1+2*i+1] : t[(2<<l)-1+2*i]; always_ff @(posedge clk) y <= t[0]; endmodule
