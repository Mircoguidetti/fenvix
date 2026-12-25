// top=t
module t(input clk, input [7:0] a, b, input [1:0] op, input en, output logic [2:0] n, output logic [7:0] g);
 wire [7:0] p; assign p[0]=1'b1; for (genvar i=1;i<8;i++) assign p[i]=p[i-1]&~a[i-1]; assign g=p&a;
 function automatic logic [2:0] enc(input logic [7:0] x); enc='0; for (int i=0;i<8;i++) if (x[i]) enc |= 3'(i); endfunction
 assign n = en ? enc(g) : '0;
endmodule
