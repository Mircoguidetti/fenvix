//C clk=2
module x1(input clk, input signed [2:0] c, output logic [63:0] o0);
wire [94:0] a = 95'h3;
wire [7:0] v1; assign v1 = 31'(c);
assign o0 = v1[a[2:0] -: 8];
endmodule
