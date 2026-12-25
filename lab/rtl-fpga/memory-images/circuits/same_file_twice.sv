// about: two memories with the same file, and the second reads another file before it
// image: first fixed, second fixed
// second: small.hex small_b.hex
module same_file_twice(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q, output reg [7:0] r);
  reg [7:0] first [0:7]; reg [7:0] second [0:7];
  initial $readmemh("small.hex", first);
  initial begin $readmemh("four.hex", second); $readmemh("small.hex", second); end
  always @(posedge clk) begin
    if (we) begin first[a] <= d; second[a] <= d; end
    q <= first[a]; r <= second[a];
  end
endmodule
