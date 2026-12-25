module a_packed_asc(input clk, input [1:0] i, j, input [3:0] d, output logic [0:3][0:2][3:0] m, output [3:0] o, output [0:7] s);
  always_ff @(posedge clk) begin m[i][j == 3 ? 0 : j] <= d; m[~i][0:1] <= {d, ~d}; end
  assign o = m[j][2]; assign s = m[i][1:2];
endmodule
