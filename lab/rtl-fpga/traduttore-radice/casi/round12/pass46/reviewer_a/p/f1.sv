module f1(input clk, input [2:0] ae, ad, input [69:0] d, e, output logic [69:0] o); logic [69:0] m [8]; always_ff @(posedge clk) begin m[0] = d; m[ad] = m[m[ad][2:0]]; o <= m[ae]; end endmodule
