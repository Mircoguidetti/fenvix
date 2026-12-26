module r4b(input clk, input [7:0] a, output logic [7:0] o);
  logic [7:0] p [0:2];
  assign p[0] = a;
  always_ff @(posedge clk) begin p[1] <= p[0]; p[2] <= p[1]; end
  assign o = p[2];
endmodule
