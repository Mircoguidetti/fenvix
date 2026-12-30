module f4(input clk, input [2:0] ae, ad, input [69:0] d, e, output logic [69:0] o); logic [69:0] c; always_ff @(posedge clk) begin c = d; c = c[3] ? c << ad : e; o <= c; end endmodule
