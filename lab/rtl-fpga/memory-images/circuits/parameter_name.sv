// about: the name of the file in a parameter, two instances
// image: one.mem loadable, other.mem loadable
// second: small.hex small_b.hex
module store #(parameter FILE = "none.hex") (input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q);
  reg [7:0] mem [0:7];
  initial $readmemh(FILE, mem);
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
module parameter_name(input clk, input we, input [2:0] a, input [7:0] d, output [7:0] q, output [7:0] r);
  store #(.FILE("small.hex")) one (clk, we, a, d, q);
  store #(.FILE("addr.hex")) other (clk, we, a, d, r);
endmodule
