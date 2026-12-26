
module ko(output [7:0] o, input [7:0] i); assign o = i; endmodule
module t_q9(input clk, input [7:0] a, output logic [7:0] y1, e1); ko k(.o({<<{y1}}), .i(a)); assign e1 = {a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7]}; endmodule
