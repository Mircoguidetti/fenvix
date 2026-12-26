// n21 bind
module chk(input [7:0] x, output [7:0] y); assign y = x + W; parameter W = 1; endmodule
module sub(input [7:0] a, output [7:0] o); localparam W = 5; wire [7:0] y; assign o = y; endmodule
bind sub chk #(.W(W)) c(.x(a), .y(y));
module t(input [7:0] a, output logic [7:0] g, h); sub u(a, g); assign h = a + 5; endmodule
