module l3(input [1:0] a, input [1:0][7:0] d, output logic [1:0][7:0] y);
 logic [7:0] m [2]; wire [7:0] c = 8'h11; assign m[0]=d[0]; assign m[1]=c;
 for (genvar i=0;i<2;i++) begin:g always @(m[i]) y[i] = m[i] ^ d[1]; end
endmodule
