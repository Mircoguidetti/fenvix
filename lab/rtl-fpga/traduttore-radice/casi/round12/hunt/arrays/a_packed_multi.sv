module a_packed_multi(input clk, input [1:0] i, j, input [3:0] d, output logic [3:0][2:0][3:0] m, output [3:0] o, output [11:0] r, output [7:0] s);
  always_ff @(posedge clk) begin m[i][j == 3 ? 0 : j] <= d; m[~i][1:0] <= {d, ~d}; end
  assign o = m[j][2]; assign r = m[i]; assign s = m[i][2:1];
endmodule
