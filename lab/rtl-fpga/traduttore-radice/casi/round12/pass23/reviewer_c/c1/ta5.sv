
module ta5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef struct packed {logic [3:0] a; int b; logic [7:0] c;} s_t; s_t s; assign s='{int:5,default:'1}; assign y=s; assign e={4'hf,32'd5,8'hff}; endmodule 
