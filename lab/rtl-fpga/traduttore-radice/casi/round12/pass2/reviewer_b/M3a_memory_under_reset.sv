//clk M3a clk=2
module M3a(input clk, rst_n, input we, input [3:0] a, input [7:0] d, output reg [3:0] n, output [7:0] q);
  reg [7:0] m [0:15];
  always @(posedge clk or negedge rst_n)
    if (!rst_n) n <= 4'd0;
    else if (we) begin m[a] <= d; n <= n + 4'd1; end   // in reset nothing reads a or d
  assign q = m[a];
endmodule
