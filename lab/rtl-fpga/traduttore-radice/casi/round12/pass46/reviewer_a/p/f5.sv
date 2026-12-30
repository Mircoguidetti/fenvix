module f5(input clk, input [2:0] ae, ad, input [69:0] d, e, output logic [69:0] o); logic [2:0] p; logic [69:0] m [8]; always_ff @(posedge clk) begin {m[p], p} = {d, ae}; o <= m[ae]; end endmodule
