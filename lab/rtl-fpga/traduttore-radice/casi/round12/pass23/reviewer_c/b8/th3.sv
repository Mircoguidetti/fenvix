package q3; typedef enum logic [2:0] {IDLE=5,RUN=6} st; endpackage import q3::*;
module th3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [2:0] s; always_ff @(posedge clk) if(en) s<=IDLE; else s<=RUN; assign y=s; logic [2:0] r; always_ff @(posedge clk) if(en) r<=5; else r<=6; assign e=r; typedef enum logic [2:0] {IDLE=1,BUSY=2} loc; endmodule 
