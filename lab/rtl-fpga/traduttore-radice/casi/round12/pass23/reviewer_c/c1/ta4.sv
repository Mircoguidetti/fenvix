
module ta4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef struct packed {logic [3:0] a; logic signed [7:0] b; logic [15:0] c;} s_t; s_t s; assign s='{default:a[3:0]}; assign y=s; assign e={a[3:0],{4'd0,a[3:0]},{12'd0,a[3:0]}}; endmodule 
