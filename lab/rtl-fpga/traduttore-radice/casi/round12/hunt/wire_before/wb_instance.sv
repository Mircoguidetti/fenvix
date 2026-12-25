module wbi(input [7:0] i, output [7:0] o); assign o = i + 1; endmodule
module wb_instance(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w; wbi u(x, w); always @(posedge clk) begin y <= w; x = x + s; end endmodule
