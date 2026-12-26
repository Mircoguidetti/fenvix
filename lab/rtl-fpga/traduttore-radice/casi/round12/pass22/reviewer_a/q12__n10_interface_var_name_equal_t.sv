// n10 interface var name equal to module local
interface i_t(input [7:0] a); localparam W = 3; logic [7:0] y; assign y = a + W; endinterface
module t(input [7:0] a, output logic [7:0] g, h); localparam W = 100; i_t i(a); assign g = i.y; assign h = a + 3; endmodule
