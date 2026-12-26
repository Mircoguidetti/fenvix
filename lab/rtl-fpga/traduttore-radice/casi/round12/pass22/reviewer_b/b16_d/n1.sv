module c #(parameter signed [15:0] COEF=0)(input signed [7:0] a, output signed [15:0] o); assign o=a+COEF; endmodule
module t(input clk, input signed [7:0] a, output [15:0] y,e); localparam signed [7:0] K=-8'sd100; c #(.COEF(K>>1)) u(a,y); wire signed [15:0] k=-16'sd100; wire [15:0] h=k>>1; assign e={{8{a[7]}},a}+h; endmodule
