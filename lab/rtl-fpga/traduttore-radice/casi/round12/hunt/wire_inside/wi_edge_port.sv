module wip(input [7:0] x, output [7:0] y); assign y = x + 3; endmodule
module wi_edge_port(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire [7:0] w; wip u(x, w); always @(posedge clk) begin x = a; q <= w; x = x ^ q; end endmodule
