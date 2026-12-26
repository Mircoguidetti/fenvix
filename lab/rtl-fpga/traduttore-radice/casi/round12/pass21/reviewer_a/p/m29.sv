
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 typedef enum logic signed [3:0] {A=-1,B=2} E; E e; assign e=E'(a[3:0]); assign g=e+0; assign h={{28{a[3]}},a[3:0]};
endmodule
