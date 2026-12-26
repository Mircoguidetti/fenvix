// ps2 parameter with range no sign, override signed
module sub #(parameter [7:0] P = 0)(input [7:0] a, output [15:0] o); assign o = P + 16'sd0; endmodule
module t(input [7:0] a, output [15:0] g, h); sub #(-1) u(a, g); assign h = 16'h00ff; endmodule
