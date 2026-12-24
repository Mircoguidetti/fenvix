// latch bank; ripple carry written as module instances
module fa(input a,b,c, output s,co); assign s=a^b^c; assign co=(a&b)|(c&(a^b)); endmodule
module b3(input clk, input rst_n, en, input [3:0] a,b, output logic q, output logic v);
  wire [4:0] c; wire [3:0] s; assign c[0]=1'b0;
  for (genvar i=0;i<4;i++) begin : g fa u(a[i],b[i],c[i],s[i],c[i+1]); end
  always_latch if (!rst_n) q <= 1'b0; else if (en) q <= c[4];
  always_latch if (en) v <= s[3];
endmodule
