module q14 #(parameter logic [7:0] T[2][2]='{default:'1})(output [31:0] o); assign o={T[0][0],T[0][1],T[1][0],T[1][1]}; endmodule
module tx14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o; q14 #(.T('{'{1,2},'{3,4}})) u(o); assign y=o; assign e=32'h01020304; endmodule 
