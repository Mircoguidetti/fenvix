module p1 #(parameter type T=logic [7:0])(input T i, output [31:0] o); assign o=i>>>1; localparam B=$bits(T); endmodule
module tt1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o; p1 #(.T(logic signed [7:0])) u(a[7:0],o); assign y=o; assign e=32'({{25{a[7]}},a[7:1]}); endmodule 
