package p;
  virtual class lim #(parameter logic [15:0] MAX = 16'd1);
    static function automatic logic [15:0] f(input logic [15:0] x); return x > MAX ? MAX : x; endfunction
  endclass
endpackage
module lim #(parameter logic [15:0] MAX = 16'd1)(input [15:0] x, output [15:0] y); assign y = x > MAX ? MAX : x; endmodule
module top(input [15:0] x, output [15:0] y, e);
  assign y = p::lim#(.MAX(8'd200 + 8'd100))::f(x);
  assign e = x > 16'd300 ? 16'd300 : x;
endmodule
