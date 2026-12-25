// about: two memories with the same file under two names (link.hex is a link to small.hex): both can be changed, and both are found under the first name
// image: first loadable, second loadable
// second: small.hex small_b.hex
module linked(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q, output reg [7:0] r);
  reg [7:0] first [0:7]; reg [7:0] second [0:7];
  initial begin $readmemh("small.hex", first); $readmemh("link.hex", second); end
  always @(posedge clk) begin
    if (we) begin first[a] <= d; second[~a] <= d; end
    q <= first[a]; r <= second[a];
  end
endmodule
