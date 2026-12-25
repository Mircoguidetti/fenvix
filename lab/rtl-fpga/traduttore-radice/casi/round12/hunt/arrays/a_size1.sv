module a_size1(input clk, input i, input [7:0] d, output [7:0] o, output [7:0] p);
  logic [7:0] m [0:0]; logic [7:0] n [0:0][0:1];
  always_ff @(posedge clk) begin m[0] <= d; n[0][i] <= m[0]; end
  assign o = m[i]; assign p = n[0][~i];
endmodule
