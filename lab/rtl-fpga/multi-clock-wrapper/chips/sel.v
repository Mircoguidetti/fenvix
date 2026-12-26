// one clock and an asynchronous reset; pick is read by no register, only by the logic of the output
module sel(input clk, input rst_n, input [7:0] d, input [7:0] pick, output [7:0] y);
  reg [7:0] q;
  always @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'd0; else q <= q + d;
  assign y = pick[0] ? ~q : q ^ pick;
endmodule
