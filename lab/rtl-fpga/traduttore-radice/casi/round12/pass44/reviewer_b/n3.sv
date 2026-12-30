module n3(input a, b, output logic [7:0] y [2]);
 wire w = a & ~a, z = 0; wire [1:0] s; assign s = {b, w};
 for (genvar i=0;i<2;i++) begin : g always @(s[i] or posedge z) y[i] = 5; end
endmodule
