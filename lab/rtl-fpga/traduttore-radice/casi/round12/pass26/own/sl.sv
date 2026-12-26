//C clk=2
module sl(input clk, input [7:0] a, b, output logic [31:0] y, z, w, x);
logic [0:3][7:0] s, t, u; logic [3:0][7:0] v;
always_comb begin s[0:3] = '{0: a, default: b}; t = '{0: a, default: b}; u = 0; u[0:2] = '{0: a, default: b}; v = 0; v[2:0] = '{0: a, default: b}; end
assign y = s, z = t, w = u, x = v;
endmodule
