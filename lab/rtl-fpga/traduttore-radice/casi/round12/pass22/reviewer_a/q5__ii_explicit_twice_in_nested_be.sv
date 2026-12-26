// ii explicit twice in nested begin
package p; localparam X = 3; endpackage package q; localparam X = 5; endpackage
module t(input [7:0] a, output logic [7:0] g, h); import p::*; always_comb begin : c import q::X; g = X + a; end assign h = a + 5; endmodule
