module tie #(parameter V=3)(output logic [3:0] o); assign o=V; endmodule
module p6(input clk, input [3:0] d, output logic [3:0] q, n); logic [3:0] e[2]='{4'd1,4'd2}; tie u(.o(e[0])); initial n=0; always @(e[0]) n=n+1; always_latch if(d[0]) q=e[0]+e[1]; endmodule
