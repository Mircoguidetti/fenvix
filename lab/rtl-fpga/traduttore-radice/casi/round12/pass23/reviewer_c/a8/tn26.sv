module xn26(output signed [7:0] o, input [7:0] d); assign o=d; endmodule
module tn26(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o; xn26 u(o,a[7:0]); assign y=o; assign e=32'({{24{a[7]}},a[7:0]}); endmodule 
