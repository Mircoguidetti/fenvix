module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire signed [15:0] A=sa; wire [15:0] B={8'b0,sa};
assign y = 16'(i[0] ? sa : b); assign r= i[0]? B : {8'b0,b};

endmodule
