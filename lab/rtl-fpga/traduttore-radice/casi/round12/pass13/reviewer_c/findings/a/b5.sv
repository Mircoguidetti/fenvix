module b5s #(parameter RST=1)(input clk, input rst, input [3:0] a, output logic [3:0] y);
  wire r = RST ? rst : 1'b0; wire k = clk;
  always_ff @(posedge k or posedge r) if (r) y <= 4'd9; else y <= y + a;
endmodule
module b5(input clk, input rst, input [3:0] a, output [3:0] y, z);
  b5s #(0) u(.clk, .rst, .a, .y); b5s #(1) v(.clk, .rst, .a, .y(z));
endmodule
