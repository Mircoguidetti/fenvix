// pk1v module unit typedef, import header
package p; typedef logic [3:0] w_t; endpackage
package q; typedef logic [6:0] w_t; endpackage
module t import p::*; (input w_t a, output logic [7:0] g, h); assign g = $bits(a); assign h = 4; endmodule
