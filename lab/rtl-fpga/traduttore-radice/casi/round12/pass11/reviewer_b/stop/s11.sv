// top=t
module t(input clk, input [7:0] a, b, output logic [7:0] y);
 wire [8:0] c; assign c[0]=1'b0;
 for (genvar i=0;i<8;i++) assign c[i+1] = (a[i]&b[i]) | (c[i]&(a[i]^b[i]));
 function automatic logic [7:0] sat(input logic [7:0] x); return x[7] ? 8'h7f : 8'h80; endfunction
 assign y = c[8] ? sat(a) : a^b^c[7:0];
endmodule
