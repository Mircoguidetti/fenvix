
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 function automatic int f(); logic [7:0] m[2][2]; m='{'{1,2},'{3,4}}; for (int i=0;i<4;i++) m[i[1]][i[0]]+=i; return m[1][1]*10+m[1][0]; endfunction localparam P=f(); assign g=P; assign h=75;
endmodule
