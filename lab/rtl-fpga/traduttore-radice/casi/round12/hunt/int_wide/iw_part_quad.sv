module iw_part_quad(input clk, input we, input [1:0] a, input [7:0] d, input [63:0] k, output logic [63:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= k; q[10 +: 32] <= 32'(m[0]) - 32'(m[1]); end
endmodule
