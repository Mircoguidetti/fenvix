module pv3(input clk, input [7:0] a, b, input [1:0] s, output logic [7:0] y, output logic [7:0] w, output [8:0] c);
 wire [8:0] cc; assign cc[0] = s[0]; for (genvar i=0;i<8;i++) assign cc[i+1] = (a[i]&b[i]) | (cc[i]&(a[i]^b[i])); assign c = cc;
 integer k; reg [7:0] n;
 always @* begin y = a; if (cc[8]) begin for (k=0;k<8;k=k+1) y[k] = b[7-k]; end end
 always @* begin w = b; if (cc[3]) begin n = a + 1; w = n; end end
endmodule
