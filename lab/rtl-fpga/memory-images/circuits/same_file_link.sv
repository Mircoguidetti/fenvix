// about: two memories with the same file under two names (link.hex is a link to small.hex), and a register that starts from a word of the second
// image: first fixed, second fixed
// second: small.hex small_b.hex
module same_file_link(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q, output reg [7:0] k);
  reg [7:0] first [0:7]; reg [7:0] second [0:7];
  initial begin $readmemh("small.hex", first); $readmemh("link.hex", second); k = second[0]; end
  always @(posedge clk) begin
    if (we) first[a] <= d;
    q <= first[a] + k; k <= k + 1;
  end
endmodule
