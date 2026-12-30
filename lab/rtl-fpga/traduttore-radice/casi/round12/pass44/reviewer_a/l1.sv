module l1(input [1:0] a, input [1:0][7:0] d, output logic [1:0][7:0] y);
 wire [1:0] k; assign k[0]=a[0]; assign k[1]=1'b1;
 for (genvar i=0;i<2;i++) begin:g always @(k[i]) y[i] = d[i] ^ {8{k[i]}}; end
endmodule
