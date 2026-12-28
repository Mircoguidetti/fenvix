module tie #(parameter V=3)(output logic [3:0] o); assign o=V; endmodule
module p8(input clk, input [3:0] d, output logic [3:0] q, n); logic [1:0][3:0] e=8'h12; tie u(.o(e[0])); logic [3:0] f=e[0]; always_ff @(posedge clk) begin q<=q+f; n<=e[0]^e[1]; end endmodule
