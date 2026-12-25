module se_out_index(input clk, input [1:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:3]; logic [1:0] p;
  task automatic t(output [1:0] i, output [7:0] y); i = i + 1; y = d; endtask
  always_ff @(posedge clk) begin p = a; t(p, m[p]); q <= m[a + 2'd1] ^ m[a]; end
endmodule
