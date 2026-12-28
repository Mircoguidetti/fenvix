module tie(output logic o); assign o=1'b1; endmodule
module p3(input clk, input [3:0] d, output logic [3:0] q, output logic [1:0] n); logic e=0; tie u(.o(e)); initial n=0; always @(posedge e) n<=n+1; always @(e) q=d; endmodule
