// $past / $sampled of arrays at constant places, enum methods, casez, unique if, interface arrays
package p; typedef enum logic [2:0] {A=1,B=3,C=4,D=6} e_t; endpackage
module t import p::*; (input clk, input [7:0] a, input s, output logic [7:0] y, output e_t e, output logic [2:0] nx, pv, output logic v);
 logic [7:0] m [2];
 always_ff @(posedge clk) begin m[0] <= a; m[1] <= m[0]; if (s) e <= e_t'(a[2:0]); else e <= e.next(); y <= $past(m[1]) ^ $past(a, 2); end
 assign nx = e.next(2); assign pv = e.prev(); assign v = e inside {A, [3'd4:3'd5]};
endmodule
