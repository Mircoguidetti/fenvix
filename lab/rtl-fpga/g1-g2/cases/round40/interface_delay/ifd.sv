interface bus_if(input [7:0] a);
  wire [7:0] #7 w;
  assign w = a;
endinterface
module ifd(input clk, input [7:0] d, output reg [7:0] q);
  bus_if b(d);
  always @(posedge clk) q <= b.w;
endmodule
