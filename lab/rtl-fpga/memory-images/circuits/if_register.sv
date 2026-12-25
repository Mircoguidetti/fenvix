// about: an `if` on a register of the initial, false for one memory and true for the other
// image: on loadable
// second: small.hex small_b.hex
module if_register(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q, output reg [7:0] r);
  reg [7:0] off [0:7]; reg [7:0] on [0:7]; reg go;
  initial begin go = 0; if (go) $readmemh("small.hex", off); go = 1; if (go) $readmemh("small.hex", on); end
  always @(posedge clk) begin go <= we; if (go) begin off[a] <= d; on[a] <= ~d; end q <= off[a]; r <= on[a]; end
endmodule
