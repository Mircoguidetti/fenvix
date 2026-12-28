module s #(parameter V=0)(input logic [3:0] i=V, output logic [3:0] o); assign o=i+1; endmodule
module j10(input clk, input [3:0] a, output [3:0] y,z, output logic [3:0] w); s #(5) u(.o(y)); s #(5) v(.i(a),.o(z)); logic [3:0] g=9; s #(7) x(.i(g),.o()); always_ff @(posedge clk) begin g<=g+a; w<=x.o; end endmodule
