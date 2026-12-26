















module f9(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [7:0] m [2]; function automatic void g(output logic [7:0] z [2], input logic [7:0] x); z = '{default: x}; z[1] = 3; endfunction always_comb g(m, a); assign o = {m[0], m[1]}; endmodule
