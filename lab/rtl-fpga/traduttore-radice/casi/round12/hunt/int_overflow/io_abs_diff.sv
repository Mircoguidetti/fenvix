module io_abs_diff(input clk, input we, input a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] t = m[0] - m[1]; assign q = t[31] ? -t : t;
endmodule
