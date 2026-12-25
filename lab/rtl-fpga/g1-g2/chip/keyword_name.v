`begin_keywords "1364-2001"
// Verilog 2001: `import` is a name. It is not an import of the module's scope (genera.py stopped), and a bench that
// reads it with its escaped name must stop the wrapper.
module kwn(input clk, input [7:0] d, output reg [7:0] q);
  reg [7:0] import;
  initial begin q = 0; import = 0; end
  always @(posedge clk) begin import <= d; q <= q + import; end
endmodule
`end_keywords
