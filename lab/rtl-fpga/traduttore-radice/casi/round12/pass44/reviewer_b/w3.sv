module w3(input x, input [7:0] a, output logic [1:0][7:0] y);
 wire [1:0] s = {x, 1'b0};
 for (genvar i=0;i<2;i++) begin : g wire t; assign t = s[i]; always @(t) y[i] = t ? a : ~a; end
endmodule
