
module ta20(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef enum logic [1:0] {A,B,C} t; t s=A; always_ff @(posedge clk) case(s) A: if(en) s<=B; B: s<=en?C:A; C: s<=A; default: s<=A; endcase assign y=s; logic [1:0] r=0; always_ff @(posedge clk) r<=r==0?en:r==1?(en?2:0):0; assign e=r; endmodule 
