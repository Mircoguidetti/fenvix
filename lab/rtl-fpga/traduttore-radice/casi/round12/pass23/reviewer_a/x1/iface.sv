//# iface
interface I #(parameter logic [15:0] Q = 0)(); logic [15:0] x; assign x = Q; endinterface
module t(input clk, input [7:0] a, output [71:0] o); localparam logic [7:0] X = 200, Y = 100; I #(.Q(X + Y)) i(); assign o = i.x ^ a; endmodule
