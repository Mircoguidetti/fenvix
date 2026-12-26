// ps1 parameter signed no range override
module sub #(parameter signed P = 0)(input [7:0] a, output [15:0] o); assign o = P + 16'sd0; endmodule
module t(input [7:0] a, output [15:0] g, h, g1, h1); sub #(8'hff) u(a, g); assign h = 16'hffff; sub #(.P(4'd9)) v(a, g1); assign h1 = 16'hfff9; endmodule
