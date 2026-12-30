module c2(input clk, input [2:0] v, input [2:0][7:0] d, output wire [7:0] bus); for (genvar i = 0; i < 3; i++) assign bus = v[i] && (v & ((1 << i) - 1)) == 0 ? d[i] : 8'bz; endmodule
