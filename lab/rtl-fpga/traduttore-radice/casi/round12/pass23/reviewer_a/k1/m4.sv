//# m4
module t(input clk, input [7:0] a, output logic [7:0] o); task automatic tk(input [3:0] x, inout [7:0] y, output [3:0] z); y = y + x; z = ~x; endtask logic [7:0] s; logic [3:0] u; always_ff @(posedge clk) begin automatic logic [7:0] v = s; tk(a[3:0], v, u); tk(u, v, u); s <= v; o <= {u, v[3:0]}; end endmodule
