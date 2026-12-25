module pe2(input clk, input [3:0] req, output reg [1:0] idx, output valid, output reg [1:0] last);
 initial last=0; assign valid=|req; always @* if(req[0]) idx=0; else if(req[1]) idx=1; else if(req[2]) idx=2; else idx=3;
 always @(posedge clk) if(valid) last<=idx;
endmodule
