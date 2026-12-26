
module ti13(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] s; initial begin case(3'd3) 0:s=1; 3:s=9; default s=2; endcase for(int i=0;i<4;i++) unique case(i) 0:s+=1;1:s+=3;2:s+=5;3:s+=7; endcase end always_ff @(posedge clk) if(en) s<=a; assign y=s; logic [7:0] r=25; always_ff @(posedge clk) if(en) r<=a; assign e=r; endmodule 
