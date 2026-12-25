module e10(input clk, input signed [3:0] a, b, input [1:0] op, input signed [15:0] c, output logic signed [31:0] y [2]);
 always_ff @(posedge clk) case (op) 2'd0: y[0] <= $signed({a, 28'd0}) / 32'(b); 2'd1: y[0] <= 32'(a) - 32'(b); 2'd2: y[0] <= {28'd0, a ^ b}; default: y[0] <= 32'(b); endcase
 always_ff @(posedge clk) y[1] <= $signed({c, 16'd0}) / 32'(c);
endmodule
