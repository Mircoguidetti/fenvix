module io_square(input clk, input we, input a, input [15:0] d, output logic q, r);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; end
  wire [31:0] p = m[0] * m[0]; assign q = p[31]; assign r = p > 32'h9000_0000;
endmodule
