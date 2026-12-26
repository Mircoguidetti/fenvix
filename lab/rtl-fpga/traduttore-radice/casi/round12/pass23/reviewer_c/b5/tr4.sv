
module tr4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=en?8'({<<{a[7:0]}}):8'd0; assign e=en?{a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}:0; endmodule 
