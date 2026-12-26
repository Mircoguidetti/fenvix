module sd0(input clk, input [3:0] x, output logic [3:0] o);
 always @(posedge clk iff x[0] or posedge clk iff x[1]) o <= x;
endmodule
module sd1(input clk, input [3:0] x, output logic [3:0] o);
 wire a = x[0], b = x[1];
 always @(posedge clk iff a or posedge clk iff b) o <= x;
endmodule
