module m #(parameter int W=4, parameter logic [W-1:0] R = '1)(input clk, rst, input [W-1:0] d, output logic [W-1:0] q); always_ff @(posedge clk or posedge rst) if (rst) q <= R; else q <= d; endmodule
module t(input clk, input rst, input [7:0] d, output [7:0] q, output [2:0] r); m #(8, 'h3C) u(.*); m #(.W(3)) v(.clk, .rst, .d(d[2:0]), .q(r)); endmodule
