
module tx10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef struct packed {logic [3:0] a; logic [3:0] b;} s; localparam s S='{a:3,default:1}; localparam T=S.a; assign y={T,S.b}; assign e={32'd3,4'd1}; endmodule 
