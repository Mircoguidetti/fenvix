//C clk=2
// Porta di clock (latch + and) accesa dal riporto di una somma a 32 bit scritta bit per bit, con la formula dei libri
module H1_icg_sommatore #(parameter N = 32)(input clk, input rst_n, input [N-1:0] a, input [N-1:0] b, output reg [7:0] count);
  reg carry; integer i;
  always @* begin
    carry = 1'b0;
    for (i = 0; i < N; i = i + 1) carry = (a[i] & b[i]) | (a[i] & carry) | (b[i] & carry);
  end
  reg en_l;
  always @* if (!clk) en_l = carry;
  wire gclk = clk & en_l;
  always @(posedge gclk or negedge rst_n) if (!rst_n) count <= 8'd0; else count <= count + 8'd1;
endmodule
