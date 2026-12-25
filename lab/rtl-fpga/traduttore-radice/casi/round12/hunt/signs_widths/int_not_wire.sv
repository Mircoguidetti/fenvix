module int_not_wire(input clk, input [3:0] a, b, output [31:0] q, output [31:0] p, output lt);
  wire [31:0] n = ~{31'b0, a == b};
  assign q = n >> 5;
  wire [31:0] k = {31'b0, a < b} - 32'd1;
  assign p = k >> 7;
  assign lt = n < {31'b0, a > b};
endmodule
