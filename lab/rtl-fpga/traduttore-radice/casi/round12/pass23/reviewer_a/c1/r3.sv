//# r3
module c #(parameter P = 1)(input [7:0] d, output [31:0] o); localparam integer Q = P*2; assign o = Q + d; endmodule
module t(input clk, input [7:0] d, output logic [31:0] o); c #(.P(2.5)) u(d,o); endmodule
