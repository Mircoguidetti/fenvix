//C clk=2
module d1(input clk, input we, input i, input [7:0] d, output [7:0] q, r, output logic [0:0] z, output logic [7:0] s); logic [7:0] m [1]; logic [0:0][7:0] p; logic [7:0] g [1:1]; always_ff @(posedge clk) begin if (we) m[0] <= d; p[0] <= m[0]; z[0] <= ^p; if (i) g[1] <= d; s <= m[i]; end assign q = p[i], r = g[i]; endmodule
