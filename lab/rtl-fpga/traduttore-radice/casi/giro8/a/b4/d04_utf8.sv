module d04_utf8(input clk, input signed [3:0] a, input [7:0] b, input [2:0] i, output reg [9:0] q);
always @(posedge clk) begin if (b == 0) $display("àèì ok"); /* però */ q <= b[i + 1] + a; end
endmodule
