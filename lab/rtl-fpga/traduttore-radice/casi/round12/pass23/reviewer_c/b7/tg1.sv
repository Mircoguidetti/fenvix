
module tg1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] c; function logic [3:0] f(input logic [3:0] q); c=q+1; return q+2; endfunction always_comb if(f(a[3:0]) inside {[2:5],9}) y={c,4'd1}; else y={c,4'd0}; wire [3:0] z=a[3:0]+2; wire [3:0] c2=a[3:0]+1; assign e={c2,3'd0,z>=2&&z<=5||z==9}; endmodule 
