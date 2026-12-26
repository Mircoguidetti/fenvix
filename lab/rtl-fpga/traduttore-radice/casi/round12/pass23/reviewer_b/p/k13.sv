module m #(parameter type T=int, parameter T V=5)(output [63:0] o); assign o=V; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [63:0] p,q,s; m u(p); m #(byte,-1) v(q); m #(.T(logic [3:0]),.V(19)) x(s); assign y=p^q^(s<<8); assign r=64'd5^64'hffffffffffffffff^64'h300;

endmodule
