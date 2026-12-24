module v_shortcirc3(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [7:0] cnt;
always @(posedge clk) begin if (a && (cnt++ > 3)) q <= 1; else q <= 2; p <= cnt; end
endmodule
