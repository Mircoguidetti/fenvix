module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module ge #(parameter logic [7:0] N = 200)(input clk, input [7:0] x, output [15:0] o); if (1) begin : g localparam logic [15:0] N = 200; end c #(.P(N + N)) u(o); endmodule
