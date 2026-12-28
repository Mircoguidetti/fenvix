module tie #(parameter V=3)(output logic [3:0] o); assign o=V; endmodule
module p9(input clk, input [3:0] d, output logic [3:0] q, n); logic [3:0] e=1; tie u(.o(e)); logic [3:0] f=e; always_ff @(posedge clk) begin q<=q+f; n<=e; end endmodule
