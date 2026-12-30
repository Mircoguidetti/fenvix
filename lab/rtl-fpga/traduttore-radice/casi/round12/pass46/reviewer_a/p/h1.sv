module h1(input clk, input [2:0] ae, ad, input [69:0] d, e, output logic [69:0] o); logic [69:0] m [8]; always_ff @(posedge clk) begin m[4] = e; m[m[4][2:0]][40:1] = d; o <= m[ae]; end endmodule
