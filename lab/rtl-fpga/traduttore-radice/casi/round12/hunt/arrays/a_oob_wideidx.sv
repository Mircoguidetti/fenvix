module a_oob_wideidx(input clk, input [31:0] i, input [39:0] k, input [7:0] d, output [7:0] o, output [7:0] p);
  logic [7:0] m [0:7];
  always_ff @(posedge clk) begin m[i] <= d; end
  assign o = m[k]; assign p = m[i % 9];
endmodule
