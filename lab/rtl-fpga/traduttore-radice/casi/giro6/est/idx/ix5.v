// scritture
module ix5(input clk, input [7:0] x, input [5:0] i6, input [2:0] i3, input signed [3:0] s4, output reg [31:0] r, output reg [31:0] s, output reg [15:0] t);
  always @(posedge clk) begin
    r[i6 +: 8] <= x;
    s[i3 -: 4] <= x[3:0];
    t[s4 - 2] <= x[0];
  end
endmodule
