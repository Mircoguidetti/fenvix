module s #(parameter N=2)(input clk, input [7:0] d, input [2:0] i, output logic [7:0] y);
 always_ff @(posedge clk) begin if (N > 4) y[i] <= d[0]; else y[i +: 4] <= d[3:0]; end
endmodule
module t(input clk, input [7:0] d, input [2:0] i, output [7:0] a, b);
 s #(2) u(.clk,.d,.i,.y(a)); s #(8) v(.clk,.d,.i,.y(b));
endmodule
