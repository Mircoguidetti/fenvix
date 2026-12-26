module r4c(input clk, input [7:0] a, input [1:0] i, output logic [7:0] o);
  logic [7:0] p [0:2][0:1];
  assign p[0] = '{a, ~a};
  always_ff @(posedge clk) begin p[1] <= p[0]; p[2] <= p[1]; end
  assign o = p[2][i[0]];
endmodule
