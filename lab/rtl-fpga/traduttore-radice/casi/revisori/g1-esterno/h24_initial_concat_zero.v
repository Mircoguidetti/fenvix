module q #(parameter P=1)(input clk, input we, input [7:0] a, output [7:0] o, output reg [7:0] z);
  reg [3:0] h, k; initial {h,k} = 8'hA5;
  always @(posedge clk) begin if (we) h <= 0; if (a[0]) k <= 0; z <= a; end
  assign o = h;
endmodule
