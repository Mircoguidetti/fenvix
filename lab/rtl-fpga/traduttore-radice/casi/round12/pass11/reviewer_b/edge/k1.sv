// top=t
module t(input clk, input [7:0] a, b, output logic [7:0] y); // a real latch-free chain; the temp is observable through a second read
 wire [8:0] c; assign c[0]=1'b0; for (genvar i=0;i<8;i++) assign c[i+1]=(a[i]&b[i])|(c[i]&(a[i]^b[i]));
 logic [7:0] keep; always_comb begin y = a^b^c[7:0]; if (c[8]) begin keep = ~a; y = keep; end end endmodule
