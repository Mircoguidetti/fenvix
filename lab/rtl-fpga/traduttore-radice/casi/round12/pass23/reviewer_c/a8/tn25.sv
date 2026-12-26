module xn25(input signed [15:0] d, output [31:0] o); assign o=d; endmodule
module tn25(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; wire [31:0] o; xn25 u(s,o); assign y=o; assign e=32'({{24{a[7]}},a[7:0]}); endmodule 
