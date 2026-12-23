module memone(input logic clk, input logic a, b, input logic we, input logic [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:0];
  always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[b]; end
endmodule
