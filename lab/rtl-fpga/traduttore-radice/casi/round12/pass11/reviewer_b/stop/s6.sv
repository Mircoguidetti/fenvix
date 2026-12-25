// top=t
module t(input clk, input [7:0] a, b, input en, output logic [7:0] n);
 function automatic logic [7:0] g2b(input logic [7:0] x); g2b[7]=x[7]; for (int i=6;i>=0;i--) g2b[i]=g2b[i+1]^x[i]; endfunction
 wire [7:0] bin; assign bin[7]=a[7]; for (genvar i=6;i>=0;i--) assign bin[i]=bin[i+1]^a[i];
 function automatic logic [7:0] mx(input logic [7:0] x, y); if (x>y) return x; return y; endfunction
 always_comb if (en) n = mx(bin, g2b(b)); else n = bin;
endmodule
