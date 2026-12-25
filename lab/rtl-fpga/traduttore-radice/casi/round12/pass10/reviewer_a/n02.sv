module n02(input clk, input [2:0] a, output reg signed [31:0] t, output reg [2:0] s);
  wire [2:0] two = 2;
  always @(posedge clk) begin
    s <= a / two;
    t <= 32'sh80000000 / (a[0] ? -1 : 2);
    if (a[1]) t <= 32'sh80000000 / (a == 3 ? -1 : 7);
  end
endmodule
