//--- pk
package P; task automatic k(input signed [3:0] i, output signed [3:0] o); o = i; endtask endpackage module t(input clk, input signed [3:0] a, output logic [7:0] y); always_ff @(posedge clk) P::k(a, y); endmodule
//--- cl
class C; static task k(input signed [3:0] i, output logic signed [3:0] o); o = i; endtask endclass module t(input clk, input signed [3:0] a, output logic [7:0] y); always_ff @(posedge clk) C::k(a, y); endmodule
//--- itf
interface I; logic [3:0] s; task automatic k(input signed [3:0] i, output signed [3:0] o); o = i; endtask endinterface module t(input clk, input signed [3:0] a, output logic [7:0] y); I i(); always_ff @(posedge clk) i.k(a, y); endmodule
//--- itfp
interface I; logic [3:0] s; task automatic k(input signed [3:0] i, output signed [3:0] o); o = i; endtask modport m(import k); endinterface module u(I.m i, input clk, input signed [3:0] a, output logic [7:0] y); always_ff @(posedge clk) i.k(a, y); endmodule module t(input clk, input signed [3:0] a, output logic [7:0] y); I i(); u x(i, clk, a, y); endmodule
//--- itfr
interface I(input clk); logic [2:0] s; logic [7:0] n; always_comb begin n = 0; repeat (s * s) n = n + 1; end endinterface module t(input clk, input [2:0] a, output logic [7:0] y); I i(clk); assign i.s = a; assign y = i.n; endmodule
//--- itfd
interface I; logic v; logic [3:0] d; endinterface module u(I i, input [3:0] a); assign i.d = a; endmodule module t(input clk, input [3:0] a, output logic [3:0] y, output logic z); I i(); u x(i, a); assign y = i.d; assign z = i.v; endmodule
//--- pkf
package P; localparam logic [3:0] K = 4'b1x01; function automatic logic h(input [3:0] a); return a == K; endfunction endpackage module t(input clk, input [3:0] a, output y, output z); assign y = P::h(a); assign z = a == P::K; endmodule
//--- pkr
package P; function automatic [7:0] h(input [2:0] a); h = 0; repeat (a * a) h = h + 1; endfunction endpackage module t(input clk, input [2:0] a, output [7:0] y); assign y = P::h(a); endmodule
//--- pkc
package P; function automatic [1:0] h(input signed [3:0] a); case (a) inside [-4'sd3:-4'sd1]: h = 1; 4'd5: h = 2; default: h = 0; endcase endfunction endpackage module t(input clk, input [3:0] a, output [1:0] y); assign y = P::h(a); endmodule
//--- pks
package P; function automatic [15:0] h(input [7:0] a); h = 8'({<<{a}}); endfunction function automatic [15:0] g(input [7:0] a); return 8'({<<{a}}); endfunction endpackage module t(input clk, input [7:0] a, output [15:0] y, z, w, output logic [15:0] v); assign y = P::h(a); assign z = P::g(a); assign w = P::h(a) + 1; always_comb begin logic [15:0] q; q = 8'({<<{a}}); v = q; end endmodule
//--- pksv
module t(input clk, input [7:0] a, output [15:0] z); typedef logic [7:0] b_t; wire [15:0] x = b_t'({<<{a}}); assign z = x; endmodule
//--- pksd
module m #(parameter W=16)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule module t(input clk, input [7:0] a, input s, output [15:0] z, output logic [15:0] y, output logic [15:0] m [2]); m u(8'({<<{a}}), z); logic [15:0] k [2]; always_comb begin k[0] = 8'({<<2{a}}); k[1] = s ? 8'({<<{a}}) : 8'd0; end assign y = k[0]; assign m = k; endmodule
