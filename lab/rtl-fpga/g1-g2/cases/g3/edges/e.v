// a counter with an enable: `last` and `next` depend on the inputs of the same cycle
module e(input clk, input rst, input en, input [3:0] step, output [3:0] next, output last, output [3:0] now, output reg [3:0] shown);
  reg [3:0] c;
  assign next = rst ? 4'd0 : en ? c + step : c;
  assign last = en && c > 4'd12;
  assign now = c;
  always @(posedge clk) begin c <= next; if (last) shown <= c; if (rst) shown <= 0; end
endmodule
