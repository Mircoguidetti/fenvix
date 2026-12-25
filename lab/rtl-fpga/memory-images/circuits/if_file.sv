// about: if (FILE != ""), true in one instance and false in the other
// image: with_file.mem loadable
// second: small.hex small_b.hex
module maybe #(parameter FILE = "") (input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q);
  reg [7:0] mem [0:7];
  initial if (FILE != "") $readmemh(FILE, mem);
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
module if_file(input clk, input we, input [2:0] a, input [7:0] d, output [7:0] q, output [7:0] r);
  maybe #(.FILE("small.hex")) with_file (clk, we, a, d, q);
  maybe without (clk, we, a, d, r);
endmodule
