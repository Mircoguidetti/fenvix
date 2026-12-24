module l7(input clk, input [3:0] d, input [1:0] i, input rst, output logic [63:0] o);
  logic [3:0][15:0] m;
  always_ff @(posedge clk) begin m[1][i*4 +: 4] <= d; if (d[0]) m[1][i] <= 1; end
  always_ff @(posedge clk) begin m[0][15:0] <= m[0] + d; m[2+i[0]] <= {m[1][7:0], m[0][7:0]}; end
  assign o = m;
endmodule
