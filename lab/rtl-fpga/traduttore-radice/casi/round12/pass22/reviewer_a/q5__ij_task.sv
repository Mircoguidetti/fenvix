// ij task
package p; task automatic k(output [7:0] y); y = 3; endtask endpackage package q; task automatic k(output [7:0] y); y = 5; endtask endpackage
module t(input [7:0] a, output logic [7:0] g, h); import p::*; import q::k; always_comb begin k(g); g = g + a; end assign h = a + 5; endmodule
