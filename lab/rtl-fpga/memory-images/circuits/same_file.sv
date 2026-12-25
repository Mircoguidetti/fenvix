// about: two memories with the same file, and the second is made of registers because it is cleared all at once
// image: first fixed
// second: small.hex small_b.hex
module same_file(input clk, input clear, input we, input [2:0] a, input [7:0] d, output [7:0] q, output [7:0] r);
  reg [7:0] first [0:7]; reg [7:0] second [0:7]; integer i;
  initial begin $readmemh("small.hex", first); $readmemh("small.hex", second); end
  always @(posedge clk) begin
    if (we) first[a] <= d;
    if (clear) for (i = 0; i < 8; i = i + 1) second[i] <= 0; else if (we) second[a] <= d;
  end
  assign q = first[a]; assign r = second[a];
endmodule
