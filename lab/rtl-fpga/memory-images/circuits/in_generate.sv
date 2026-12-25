// about: inside generate
// image: lane[0].mem loadable, lane[1].mem loadable
// second: small.hex small_b.hex
module in_generate(input clk, input we, input [2:0] a, input [7:0] d, output [15:0] q);
  genvar g;
  generate for (g = 0; g < 2; g = g + 1) begin : lane
    reg [7:0] mem [0:7]; reg [7:0] o;
    if (g == 0) begin : f initial $readmemh("small.hex", mem); end else begin : f initial $readmemh("addr.hex", mem); end
    always @(posedge clk) begin if (we) mem[a] <= d; o <= mem[a]; end
    assign q[8*g +: 8] = o;
  end endgenerate
endmodule
