
module tn5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); struct packed {logic [15:0] h; logic [15:0] l;} s; assign s='{h:a[7:0]+b[7:0],l:~a[7:0]}; assign y=s; assign e={16'(a[7:0])+16'(b[7:0]),8'hff,~a[7:0]}; endmodule 
