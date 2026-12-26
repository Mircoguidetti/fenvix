
module ta3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef struct packed {logic [3:0] a; logic signed [3:0] b; struct packed {logic x; logic [2:0] z;} c;} s_t; s_t s; assign s='{a:a[3:0],b:-1,c:'{x:1,z:'1}}; assign y=s; assign e={a[3:0],4'hf,4'hf}; endmodule 
