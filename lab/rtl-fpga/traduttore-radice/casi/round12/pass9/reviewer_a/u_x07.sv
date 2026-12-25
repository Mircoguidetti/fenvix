module t(input clk, input [6:0] a, output [6:0] y); wire [6:0] w; so u(.o(w)); si v(.i(w), .y(y)); assign (supply1, supply0) w = a; endmodule
module so(output [6:0] o); assign o = 7'h12; endmodule
module si(input [6:0] i, output [6:0] y); assign y = i + 7'd1; endmodule
