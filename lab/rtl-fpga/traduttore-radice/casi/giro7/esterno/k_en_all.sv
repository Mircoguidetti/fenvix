module cc #(parameter EN = 1'b0, parameter W = 4)(input clk, input [7:0] x, output reg [15:0] y); generate if (EN == 1'b1) begin always @(posedge clk) y <= x; end else begin always @(posedge clk) y <= x + 9; end endgenerate endmodule 
module k_en_all(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
 cc #(.EN('1)) u(clk, d, q);
endmodule
