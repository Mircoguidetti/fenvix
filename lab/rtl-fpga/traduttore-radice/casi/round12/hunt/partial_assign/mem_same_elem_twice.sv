module mem_same_elem_twice(input clk, input [1:0] a, b, input c, input [7:0] d, e, output logic [7:0] o);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) begin m[a] <= d; if (c) m[b] <= e; m[a][0] <= 1'b1; end
  assign o = m[b];
endmodule
