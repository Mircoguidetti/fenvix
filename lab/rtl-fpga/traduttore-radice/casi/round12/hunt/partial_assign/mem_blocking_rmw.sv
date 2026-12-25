module mem_blocking_rmw(input clk, input [1:0] a, b, input [7:0] d, output logic [7:0] o);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) begin m[a] = m[a] + d; m[b][3:0] = m[a][7:4]; o <= m[b]; end
endmodule
