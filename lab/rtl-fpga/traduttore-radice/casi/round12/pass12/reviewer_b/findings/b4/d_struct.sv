//T d_struct
module d_struct(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
struct packed {logic [3:0] h,l;} t; assign t = a; assign y = t.h/a[7:4]; assign z = t.l/t.l;
endmodule
