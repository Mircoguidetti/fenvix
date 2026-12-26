module u #(parameter W = 8)(input [7:0] x, output [W-1:0] y); assign y = ~x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(.W(4)) i1(.*); wire [3:0] y; wire [7:0] x = a; assign o = y; assign e = a[3:0] ^ 4'hf;
endmodule
