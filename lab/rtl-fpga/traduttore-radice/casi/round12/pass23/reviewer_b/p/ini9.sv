module rom #(parameter D=8, parameter logic [7:0] I [D]='{default:8'h3})(input clk, input [2:0] a, output logic [7:0] q); logic [7:0] m[D]; initial m=I; always_ff @(posedge clk) q<=m[a]; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] q1,q2; rom r1(clk,i,q1); rom #(.I('{1,2,4,8,16,32,64,128})) r2(clk,i,q2); assign y={q1,q2}; always_ff @(posedge clk) r<={8'd3,8'd1<<i}; 

endmodule
