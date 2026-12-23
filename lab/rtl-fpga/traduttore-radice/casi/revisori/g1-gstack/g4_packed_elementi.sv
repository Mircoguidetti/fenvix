module q(input logic clk, input logic we, input logic [3:0] x, output logic [3:0] o0, output logic [3:0] o1);
  logic [3:0][3:0] p;
  always_ff @(posedge clk) if (we) begin p[0] <= x; p[1] <= p[0]; p[2] <= p[1]; p[3] <= p[2]; end
  assign o0 = p[0]; assign o1 = p[3];
endmodule
