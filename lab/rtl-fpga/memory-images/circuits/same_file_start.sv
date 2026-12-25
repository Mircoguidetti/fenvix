// about: two memories with the same file, and a register that starts from a word of the second: nobody needs the second any more after that, and the compiler takes it away
// image: first fixed, second fixed
// second: small.hex small_b.hex
module same_file_start(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q, output reg [7:0] k);
  reg [7:0] first [0:7]; reg [7:0] second [0:7];
  initial $readmemh("small.hex", first);
  initial begin $readmemh("small.hex", second); k = second[0]; end
  always @(posedge clk) begin
    if (we) begin first[a] <= d; second[a] <= d; end
    q <= first[a]; k <= k + 1;
  end
endmodule
